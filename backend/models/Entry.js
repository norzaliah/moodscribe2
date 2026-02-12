// models/Entry.js
const mongoose = require('mongoose');

const entrySchema = new mongoose.Schema({
  // CHANGE THIS: Rename 'user' to 'userId' to match your routes
  userId: { 
    type: mongoose.Schema.Types.ObjectId, 
    ref: 'User', 
    required: true 
  },
  title: { type: String, required: true },
  content: { type: String, required: true },
  mood: { type: String, default: 'neutral' },
  date: { type: Date, default: Date.now },
  images: [{ type: String }], // This is correct (Array of strings)
  location: { type: String, default: '' }
});

module.exports = mongoose.model('Entry', entrySchema);