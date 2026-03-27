const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Message = require('../models/Message');

// Map of userId -> socketId for online user tracking
const onlineUsers = new Map();

const initializeSocket = (io) => {
  // Socket.io authentication middleware
  io.use(async (socket, next) => {
    try {
      const token = socket.handshake.auth.token;
      if (!token) {
        return next(new Error('Authentication required'));
      }

      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const user = await User.findById(decoded.userId);
      if (!user) {
        return next(new Error('User not found'));
      }

      socket.userId = user._id.toString();
      socket.userName = user.name;
      next();
    } catch (error) {
      next(new Error('Invalid token'));
    }
  });

  io.on('connection', async (socket) => {
    const userId = socket.userId;
    console.log(`User connected: ${socket.userName} (${userId})`);

    // Add user to online users map
    onlineUsers.set(userId, socket.id);

    // Update user online status in DB
    await User.findByIdAndUpdate(userId, {
      onlineStatus: true,
      lastSeen: new Date(),
    });

    // Broadcast online status to all connected users
    io.emit('user_online', {
      userId,
      onlineStatus: true,
    });

    // Send current online users list to the newly connected user
    const onlineUserIds = Array.from(onlineUsers.keys());
    socket.emit('online_users', onlineUserIds);

    // Handle sending messages
    socket.on('send_message', async (data) => {
      try {
        const { receiverId, message, type } = data;

        // Save message to database
        const newMessage = await Message.create({
          senderId: userId,
          receiverId,
          message,
          type: type || 'text',
          delivered: onlineUsers.has(receiverId),
        });

        const populatedMessage = await Message.findById(newMessage._id)
          .populate('senderId', 'name profileImage')
          .populate('receiverId', 'name profileImage');

        // Send to receiver if online
        const receiverSocketId = onlineUsers.get(receiverId);
        if (receiverSocketId) {
          io.to(receiverSocketId).emit('receive_message', populatedMessage);
        }

        // Confirm to sender
        socket.emit('message_sent', populatedMessage);
      } catch (error) {
        socket.emit('message_error', { error: error.message });
      }
    });

    // Handle typing indicator
    socket.on('typing', (data) => {
      const { receiverId } = data;
      const receiverSocketId = onlineUsers.get(receiverId);
      if (receiverSocketId) {
        io.to(receiverSocketId).emit('user_typing', {
          userId,
          isTyping: true,
        });
      }
    });

    // Handle stop typing
    socket.on('stop_typing', (data) => {
      const { receiverId } = data;
      const receiverSocketId = onlineUsers.get(receiverId);
      if (receiverSocketId) {
        io.to(receiverSocketId).emit('user_typing', {
          userId,
          isTyping: false,
        });
      }
    });

    // Handle message seen
    socket.on('message_seen', async (data) => {
      try {
        const { senderId } = data;

        // Update messages as seen in DB
        await Message.updateMany(
          { senderId, receiverId: userId, seen: false },
          { seen: true }
        );

        // Notify sender that messages were seen
        const senderSocketId = onlineUsers.get(senderId);
        if (senderSocketId) {
          io.to(senderSocketId).emit('messages_seen', {
            readerId: userId,
          });
        }
      } catch (error) {
        console.error('Error marking messages as seen:', error);
      }
    });

    // Handle message delivered acknowledgment
    socket.on('message_delivered', async (data) => {
      try {
        const { messageId } = data;
        await Message.findByIdAndUpdate(messageId, { delivered: true });

        const msg = await Message.findById(messageId);
        if (msg) {
          const senderSocketId = onlineUsers.get(msg.senderId.toString());
          if (senderSocketId) {
            io.to(senderSocketId).emit('delivery_status', {
              messageId,
              delivered: true,
            });
          }
        }
      } catch (error) {
        console.error('Error updating delivery status:', error);
      }
    });

    // Handle disconnect
    socket.on('disconnect', async () => {
      console.log(`User disconnected: ${socket.userName} (${userId})`);

      onlineUsers.delete(userId);

      // Update user status in DB
      await User.findByIdAndUpdate(userId, {
        onlineStatus: false,
        lastSeen: new Date(),
      });

      // Broadcast offline status
      io.emit('user_offline', {
        userId,
        onlineStatus: false,
        lastSeen: new Date(),
      });
    });
  });
};

module.exports = initializeSocket;
