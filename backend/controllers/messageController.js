const Message = require('../models/Message');

// Get conversation between two users
const getMessages = async (req, res) => {
  try {
    const { userId } = req.params;
    const currentUserId = req.userId;

    const messages = await Message.find({
      $or: [
        { senderId: currentUserId, receiverId: userId },
        { senderId: userId, receiverId: currentUserId },
      ],
    })
      .sort({ createdAt: 1 })
      .populate('senderId', 'name profileImage')
      .populate('receiverId', 'name profileImage');

    res.json({ messages });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};

// Send a message (REST fallback, primary is via Socket.io)
const sendMessage = async (req, res) => {
  try {
    const { receiverId, message, type } = req.body;
    const senderId = req.userId;

    if (!receiverId || !message) {
      return res.status(400).json({ message: 'Receiver and message are required' });
    }

    const newMessage = await Message.create({
      senderId,
      receiverId,
      message,
      type: type || 'text',
    });

    const populatedMessage = await Message.findById(newMessage._id)
      .populate('senderId', 'name profileImage')
      .populate('receiverId', 'name profileImage');

    res.status(201).json({ message: populatedMessage });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};

// Mark messages as seen
const markAsSeen = async (req, res) => {
  try {
    const { senderId } = req.params;
    const receiverId = req.userId;

    await Message.updateMany(
      { senderId, receiverId, seen: false },
      { seen: true }
    );

    res.json({ message: 'Messages marked as seen' });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};

// Get recent conversations (last message with each user)
const getConversations = async (req, res) => {
  try {
    const currentUserId = req.userId;

    const conversations = await Message.aggregate([
      {
        $match: {
          $or: [
            { senderId: currentUserId },
            { receiverId: currentUserId },
          ],
        },
      },
      {
        $sort: { createdAt: -1 },
      },
      {
        $group: {
          _id: {
            $cond: {
              if: { $eq: ['$senderId', currentUserId] },
              then: '$receiverId',
              else: '$senderId',
            },
          },
          lastMessage: { $first: '$$ROOT' },
          unreadCount: {
            $sum: {
              $cond: [
                {
                  $and: [
                    { $eq: ['$receiverId', currentUserId] },
                    { $eq: ['$seen', false] },
                  ],
                },
                1,
                0,
              ],
            },
          },
        },
      },
      {
        $lookup: {
          from: 'users',
          localField: '_id',
          foreignField: '_id',
          as: 'userInfo',
        },
      },
      {
        $unwind: '$userInfo',
      },
      {
        $project: {
          _id: 1,
          lastMessage: 1,
          unreadCount: 1,
          'userInfo.name': 1,
          'userInfo.email': 1,
          'userInfo.profileImage': 1,
          'userInfo.onlineStatus': 1,
          'userInfo.lastSeen': 1,
        },
      },
      {
        $sort: { 'lastMessage.createdAt': -1 },
      },
    ]);

    res.json({ conversations });
  } catch (error) {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};

module.exports = { getMessages, sendMessage, markAsSeen, getConversations };
