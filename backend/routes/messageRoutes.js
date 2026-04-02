const express = require('express');
const multer = require('multer');
const path = require('path');
const {
  getMessages,
  sendMessage,
  markAsSeen,
  getConversations,
} = require('../controllers/messageController');
const auth = require('../middleware/auth');

const router = express.Router();

// Configure multer for image messages
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, 'uploads/');
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, 'msg-' + uniqueSuffix + path.extname(file.originalname));
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB limit
});

router.get('/conversations', auth, getConversations);
router.get('/:userId', auth, getMessages);
router.post('/', auth, upload.single('image'), sendMessage);
router.put('/seen/:senderId', auth, markAsSeen);

module.exports = router;
