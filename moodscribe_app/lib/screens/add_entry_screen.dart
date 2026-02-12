// lib/screens/add_entry_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/diary_service.dart';
import '../models/entry.dart';

class AddEntryScreen extends StatefulWidget {
  final Entry? entry;

  const AddEntryScreen({super.key, this.entry});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final PageController _pageController = PageController();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final DiaryService _diaryService = DiaryService();

  String _selectedMood = 'happy';
  final List<File> _selectedImages = [];
  List<String> _existingImageUrls = [];
  String _location = '';
  bool _isLoading = false;
  bool _isGettingLocation = false;
  int _currentPage = 0;

  final ImagePicker _picker = ImagePicker();

  // --- COLOR PALETTE ---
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
    if (widget.entry != null) {
      _titleController.text = widget.entry!.title;
      _contentController.text = widget.entry!.content;
      _selectedMood = widget.entry!.mood;
      _location = widget.entry!.location;
      _existingImageUrls = widget.entry!.images;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((xf) => File(xf.path)));
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      Position position = await Geolocator.getCurrentPosition();
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        setState(
          () =>
              _location = "${placemarks[0].locality}, ${placemarks[0].country}",
        );
      }
    } catch (e) {
      print("GPS Error: $e");
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  void _saveEntry() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
      return;
    }
    setState(() => _isLoading = true);

    List<String> newImagePaths = _selectedImages.map((f) => f.path).toList();

    bool success;
    if (widget.entry == null) {
      success = await _diaryService.createEntry(
        _titleController.text,
        _contentController.text,
        _selectedMood,
        newImagePaths,
        _location,
      );
    } else {
      success = await _diaryService.updateEntry(
        widget.entry!.id,
        _titleController.text,
        _contentController.text,
        _selectedMood,
        newImagePaths,
        _location,
      );
    }

    setState(() => _isLoading = false);
    if (success && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Text(
          widget.entry != null ? 'Edit Entry' : 'New Entry',
          style: TextStyle(color: _headingColor),
        ),
        backgroundColor: _surfaceColor,
        iconTheme: IconThemeData(color: _headingColor),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [_buildPageOne(), _buildPageTwo()],
            ),
          ),
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: _surfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage == 0)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: _bodyColor)),
            )
          else
            TextButton(
              onPressed: () => _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              ),
              child: Text("Back", style: TextStyle(color: _secondaryColor)),
            ),
          Row(
            children: List.generate(
              2,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPage == index
                      ? _secondaryColor
                      : _bodyColor.withOpacity(0.3),
                ),
              ),
            ),
          ),
          if (_currentPage == 0)
            ElevatedButton(
              onPressed: () => _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                "Next",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          else
            ElevatedButton(
              onPressed: _isLoading ? null : _saveEntry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "Save",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildPageOne() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Write your thoughts ✍️",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _secondaryColor,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            style: TextStyle(color: _headingColor),
            cursorColor: _primaryColor,
            decoration: InputDecoration(
              labelText: 'Title',
              labelStyle: TextStyle(color: _bodyColor),
              hintText: "E.g., Exam Day",
              hintStyle: TextStyle(color: _bodyColor.withOpacity(0.5)),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _bodyColor.withOpacity(0.3)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _primaryColor),
              ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedMood,
            dropdownColor: _surfaceColor,
            style: TextStyle(color: _headingColor),
            decoration: InputDecoration(
              labelText: 'Mood',
              labelStyle: TextStyle(color: _bodyColor),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _bodyColor.withOpacity(0.3)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _primaryColor),
              ),
            ),
            items: ['happy', 'sad', 'angry', 'neutral']
                .map(
                  (m) => DropdownMenuItem(
                    value: m,
                    child: Text(
                      m.toUpperCase(),
                      style: TextStyle(color: _headingColor),
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) => setState(() => _selectedMood = val!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _contentController,
            maxLines: 8,
            style: TextStyle(color: _headingColor),
            cursorColor: _primaryColor,
            decoration: InputDecoration(
              labelText: 'Dear Diary...',
              labelStyle: TextStyle(color: _bodyColor),
              alignLabelWithHint: true,
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _bodyColor.withOpacity(0.3)),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _primaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageTwo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Add details 📸",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _secondaryColor,
            ),
          ),
          const SizedBox(height: 20),
          // Location
          ListTile(
            tileColor: _surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: _bodyColor.withOpacity(0.1)),
            ),
            leading: Icon(Icons.location_on, color: _secondaryColor),
            title: Text(
              _location.isEmpty ? "No Location Tagged" : _location,
              style: TextStyle(color: _headingColor),
            ),
            trailing: _isGettingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: Icon(Icons.my_location, color: _secondaryColor),
                    onPressed: _getCurrentLocation,
                  ),
          ),
          const SizedBox(height: 20),

          // --- GALLERY SECTION ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Photos",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _headingColor,
                ),
              ),
              TextButton.icon(
                onPressed: _pickImages,
                icon: Icon(Icons.add_a_photo, color: _secondaryColor),
                label: Text("Add", style: TextStyle(color: _secondaryColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 120,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ..._existingImageUrls.map(
                  (url) => Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        url,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                ..._selectedImages.map(
                  (file) => Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            file,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedImages.remove(file)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
