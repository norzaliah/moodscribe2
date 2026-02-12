import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:light/light.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/entry.dart';
import '../services/diary_service.dart';
import '../services/theme_service.dart';
import 'add_entry_screen.dart';
import '../cubits/auth_cubit.dart';
import 'settings_screen.dart';
import 'calendar_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  final DiaryService _diaryService = DiaryService();

  List<Entry> _allEntries = [];
  List<Entry> _filteredEntries = [];
  bool _isLoading = true;
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();

  int _totalWords = 0;
  int _daysJournaled = 0;

  StreamSubscription? _shakeSubscription;
  DateTime _lastShakeTime = DateTime.now();

  StreamSubscription? _lightSubscription;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _bgColor =>
      _isDark ? const Color(0xFF0B0C15) : const Color(0xFFF4F6F9);
  Color get _surfaceColor =>
      _isDark ? const Color(0xFF1F2235) : const Color(0xFFFFFFFF);
  Color get _primaryColor => const Color(0xFFF72585);
  Color get _secondaryColor =>
      _isDark ? const Color(0xFF4CC9F0) : const Color(0xFF3A0CA3);
  Color get _headingColor =>
      _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF0B0C15);
  Color get _bodyColor =>
      _isDark ? const Color(0xFFA0A0C0) : const Color(0xFF5C5E70);

  @override
  void initState() {
    super.initState();
    _loadEntries();
    _searchController.addListener(_onSearchChanged);
    _initShakeListener();
    _initLightSensor();
  }

  @override
  void dispose() {
    _lightSubscription?.cancel();
    _shakeSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await _diaryService.getEntries();
    entries.sort((a, b) => b.date.compareTo(a.date));

    int words = 0;
    Set<String> uniqueDays = {};
    for (var entry in entries) {
      words += entry.content.split(' ').length;
      uniqueDays.add(DateFormat('yyyy-MM-dd').format(entry.date));
    }

    if (mounted) {
      setState(() {
        _allEntries = entries;
        _filteredEntries = entries;
        _isLoading = false;
        _totalWords = words;
        _daysJournaled = uniqueDays.length;
      });
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEntries = _allEntries.where((entry) {
        return entry.title.toLowerCase().contains(query) ||
            entry.content.toLowerCase().contains(query) ||
            entry.mood.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _initShakeListener() {
    _shakeSubscription = accelerometerEventStream().listen((event) {
      final now = DateTime.now();
      if (now.difference(_lastShakeTime).inMilliseconds < 1500) return;

      double magnitude = sqrt(
        pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2),
      );

      if (magnitude > 25.0) {
        if (ModalRoute.of(context)?.isCurrent == true) {
          _lastShakeTime = now;
          _onShakeDetected();
        }
      }
    });
  }

  void _initLightSensor() {
    try {
      _lightSubscription = Light().lightSensorStream.listen((lux) {
        if (!ThemeService().useSensor) return;

        final isDarkEnvironment = lux < 50;
        final currentMode = ThemeService().themeMode;

        if (isDarkEnvironment && currentMode != ThemeMode.dark) {
          ThemeService().setDarkMode(true);
        } else if (!isDarkEnvironment && currentMode != ThemeMode.light) {
          ThemeService().setDarkMode(false);
        }
      });
    } catch (e) {
      print("Light Sensor Error: $e");
    }
  }

  void _onShakeDetected() async {
    if (!mounted) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEntryScreen()),
    );
    if (result == true) {
      setState(() => _currentTab = 0);
      _loadEntries();
    }
  }

  void _editEntry(Entry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEntryScreen(entry: entry)),
    );
    if (result == true) _loadEntries();
  }

  void _deleteEntry(String id) async {
    await _diaryService.deleteEntry(id);
    _loadEntries();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Entry deleted')));
    }
  }

  Future<bool?> _showDeleteConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Entry?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final entryDate = DateTime(date.year, date.month, date.day);

    if (entryDate == today) return "Today";
    if (entryDate == yesterday) return "Yesterday";
    return DateFormat('d MMMM').format(date);
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
            decoration: BoxDecoration(
              color: _surfaceColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!_isSearchActive) ...[
                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, state) {
                          String displayUser = 'Friend';
                          String? displayImage;
                          if (state is AuthLoaded) {
                            displayUser = state.username;
                            displayImage = state.imagePath;
                          }

                          return Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundImage:
                                    displayImage != null &&
                                        displayImage.isNotEmpty
                                    ? FileImage(File(displayImage))
                                          as ImageProvider
                                    : const NetworkImage(
                                        'https://i.pravatar.cc/100?img=3',
                                      ),
                              ),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Hi!",
                                    style: TextStyle(
                                      color: _headingColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    displayUser,
                                    style: TextStyle(
                                      color: _headingColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => _isSearchActive = true),
                        icon: Icon(
                          Icons.search,
                          color: _headingColor,
                          size: 30,
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          style: TextStyle(color: _headingColor),
                          decoration: InputDecoration(
                            hintText: "Search memories...",
                            hintStyle: TextStyle(
                              color: _bodyColor.withOpacity(0.7),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: _isDark
                                ? Colors.white.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            prefixIcon: Icon(
                              Icons.search,
                              color: _headingColor,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isSearchActive = false;
                            _searchController.clear();
                            _filteredEntries = _allEntries;
                          });
                        },
                        icon: Icon(Icons.close, color: _headingColor, size: 30),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 25),
                Text(
                  "Welcome back,\nWhat's on your mind?",
                  style: TextStyle(
                    color: _headingColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem(
                      Icons.book,
                      _filteredEntries.length.toString(),
                      "Memories",
                    ),
                    Container(
                      height: 35,
                      width: 1,
                      color: _bodyColor.withOpacity(0.3),
                    ),
                    _buildStatItem(
                      Icons.format_quote,
                      _totalWords.toString(),
                      "Words Written",
                    ),
                    Container(
                      height: 35,
                      width: 1,
                      color: _bodyColor.withOpacity(0.3),
                    ),
                    _buildStatItem(
                      Icons.calendar_today,
                      _daysJournaled.toString(),
                      "Active Days",
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredEntries.isEmpty
                ? Column(
                    children: [
                      Lottie.asset('assets/animations/empty.json', height: 200),
                      const SizedBox(height: 20),
                      Text(
                        "No memories yet.\nTap + to create your first entry!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _bodyColor, fontSize: 16),
                      ),
                    ],
                  )
                : Column(
                    children: _filteredEntries.map((entry) {
                      return _buildEntryCard(entry);
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String count, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _bodyColor, size: 18),
            const SizedBox(width: 8),
            Text(
              count,
              style: TextStyle(
                color: _headingColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: _bodyColor, fontSize: 12)),
      ],
    );
  }

  void _openFullScreenImage(
    BuildContext context,
    List<String> images,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          int currentIndex = initialIndex;
          final PageController pageController = PageController(
            initialPage: initialIndex,
          );

          return StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(
                  backgroundColor: Colors.black,
                  iconTheme: const IconThemeData(color: Colors.white),
                  elevation: 0,
                ),
                body: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    PageView.builder(
                      controller: pageController,
                      onPageChanged: (index) =>
                          setState(() => currentIndex = index),
                      itemCount: images.length,
                      itemBuilder: (context, index) {
                        return Center(
                          child: InteractiveViewer(
                            child: Image.network(images[index]),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${currentIndex + 1}/${images.length}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEntryCard(Entry entry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 16.0),
          child: Text(
            _getDateLabel(entry.date),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _headingColor,
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: Slidable(
            key: Key(entry.id),
            endActionPane: ActionPane(
              motion: const ScrollMotion(),
              children: [
                CustomSlidableAction(
                  onPressed: (context) => _editEntry(entry),
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  child: Center(
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _secondaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, size: 24),
                    ),
                  ),
                ),
                CustomSlidableAction(
                  onPressed: (context) async {
                    final confirm = await _showDeleteConfirmation();
                    if (confirm == true) _deleteEntry(entry.id);
                  },
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  child: Center(
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF453A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delete, size: 24),
                    ),
                  ),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('EEEE, d MMMM yyyy').format(entry.date),
                          style: TextStyle(
                            color: _bodyColor.withOpacity(0.7),
                            fontSize: 12,
                          ),
                        ),
                        Theme(
                          data: Theme.of(context).copyWith(
                            iconTheme: IconThemeData(
                              color: _bodyColor.withOpacity(0.7),
                            ),
                          ),
                          child: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz),
                            color: _surfaceColor,
                            surfaceTintColor: _surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (String result) async {
                              if (result == 'edit') {
                                _editEntry(entry);
                              } else if (result == 'delete') {
                                final confirm = await _showDeleteConfirmation();
                                if (confirm == true) _deleteEntry(entry.id);
                              }
                            },
                            itemBuilder: (BuildContext context) =>
                                <PopupMenuEntry<String>>[
                                  PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        const Icon(Icons.edit, size: 20),
                                        const SizedBox(width: 12),
                                        Text(
                                          'Edit',
                                          style: TextStyle(
                                            color: _headingColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuDivider(height: 1),
                                  const PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          color: Color(0xFFFF453A),
                                          size: 20,
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: Color(0xFFFF453A),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.images.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        height: 200,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 3,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: GestureDetector(
                                  onTap: () => _openFullScreenImage(
                                    context,
                                    entry.images,
                                    0,
                                  ),
                                  child: Image.network(
                                    entry.images[0],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            if (entry.images.length > 1) ...[
                              const SizedBox(width: 4),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: GestureDetector(
                                          onTap: () => _openFullScreenImage(
                                            context,
                                            entry.images,
                                            1,
                                          ),
                                          child: Image.network(
                                            entry.images[1],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (entry.images.length > 2) ...[
                                      const SizedBox(height: 4),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: GestureDetector(
                                            onTap: () => _openFullScreenImage(
                                              context,
                                              entry.images,
                                              2,
                                            ),
                                            child: Image.network(
                                              entry.images[2],
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _headingColor,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.content,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _bodyColor,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderTab(String title, IconData icon) => Container(
    color: _bgColor,
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: _bodyColor),
          Text(title, style: TextStyle(fontSize: 24, color: _bodyColor)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget activePage = _buildHomeTab();
    switch (_currentTab) {
      case 1:
        activePage = CalendarScreen(entries: _allEntries);
        break;
      case 2:
        activePage = StatsScreen(entries: _allEntries);
        break;
      case 3:
        activePage = const SettingsScreen();
        break;
    }

    return Scaffold(
      backgroundColor: _bgColor,
      extendBody: true,
      body: activePage,

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEntryScreen()),
          );
          if (result == true) {
            setState(() => _currentTab = 0);
            _loadEntries();
          }
        },
        backgroundColor: _primaryColor,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 12.0,
        color: _surfaceColor,
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.grid_view,
                    color: _currentTab == 0 ? _primaryColor : _bodyColor,
                    size: _currentTab == 0 ? 30 : 24,
                  ),
                  onPressed: () {
                    setState(() => _currentTab = 0);
                    context.read<AuthCubit>().loadUser();
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                IconButton(
                  icon: Icon(
                    Icons.calendar_month,
                    color: _currentTab == 1 ? _primaryColor : _bodyColor,
                    size: _currentTab == 1 ? 30 : 24,
                  ),
                  onPressed: () => setState(() => _currentTab = 1),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.bar_chart,
                    color: _currentTab == 2 ? _primaryColor : _bodyColor,
                    size: _currentTab == 2 ? 30 : 24,
                  ),
                  onPressed: () => setState(() => _currentTab = 2),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                IconButton(
                  icon: Icon(
                    Icons.person,
                    color: _currentTab == 3 ? _primaryColor : _bodyColor,
                    size: _currentTab == 3 ? 30 : 24,
                  ),
                  onPressed: () => setState(() => _currentTab = 3),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
