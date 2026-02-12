// backend/routes/diary.js
const express = require('express');
const router = express.Router();
const Entry = require('../models/Entry');
const auth = require('../middleware/auth');
const multer = require('multer');
const path = require('path');
const fs = require('fs');

// --- MULTER SETUP FOR MULTIPLE IMAGES ---
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const dir = 'uploads/';
    if (!fs.existsSync(dir)) fs.mkdirSync(dir);
    cb(null, dir);
  },
  filename: (req, file, cb) => {
    cb(null, 'entry-' + Date.now() + path.extname(file.originalname));
  }
});

// Changed to .array() to accept multiple files with field name 'images'
const upload = multer({ storage: storage }).array('images', 5); 

// GET all entries for a user
router.get('/:userId', auth, async (req, res) => {
  try {
    const entries = await Entry.find({ userId: req.params.userId }).sort({ date: -1 });
    res.json(entries);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

// POST create a new entry (with multiple images)
router.post('/add', auth, (req, res) => {
  upload(req, res, async (err) => {
    if (err) return res.status(500).json({ message: err.message });

    const { title, content, mood, date, location, user } = req.body;
    
    // Map through uploaded files to get their paths
    let imagePaths = [];
    if (req.files && req.files.length > 0) {
      imagePaths = req.files.map(file => file.path.replace(/\\/g, "/"));
    }

    const newEntry = new Entry({
      userId: user,
      title,
      content,
      mood,
      date,
      images: imagePaths, // Save array of paths
      location: req.body.location || ''
    });

    try {
      const savedEntry = await newEntry.save();
      res.status(201).json(savedEntry);
    } catch (dbErr) {
      res.status(400).json({ message: dbErr.message });
    }
  });
});

// PUT update an entry (complicated with multiple images, simplified for now)
// NOTE: This simple version appends new images. Deleting old ones is complex.
router.put('/update/:id', auth, (req, res) => {
    upload(req, res, async (err) => {
      if (err) return res.status(500).json({ message: err.message });
  
      const { title, content, mood, location } = req.body;
      
      let updateData = {
        title,
        content,
        mood,
        date: Date.now(),
        location: req.body.location || ''
      };

      // If new images are uploaded, add them to the list
      if (req.files && req.files.length > 0) {
        const newPaths = req.files.map(file => file.path.replace(/\\/g, "/"));
        // We need to find the entry first to add to existing images
        const entry = await Entry.findById(req.params.id);
        updateData.images = [...entry.images, ...newPaths];
      }
  
      try {
        const updatedEntry = await Entry.findByIdAndUpdate(req.params.id, updateData, { new: true });
        res.json(updatedEntry);
      } catch (dbErr) {
        res.status(400).json({ message: dbErr.message });
      }
    });
  });

// DELETE an entry
router.delete('/:id', auth, async (req, res) => {
  try {
    const entry = await Entry.findById(req.params.id);
    if (!entry) return res.status(404).json({ message: 'Entry not found' });

    // Delete all associated image files
    if (entry.images && entry.images.length > 0) {
      entry.images.forEach(imagePath => {
        const fullPath = path.join(__dirname, '..', imagePath);
        if (fs.existsSync(fullPath)) {
            fs.unlinkSync(fullPath);
        }
      });
    }

    await Entry.findByIdAndDelete(req.params.id);
    res.json({ message: 'Entry and images deleted' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
});

module.exports = router;