import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:chat_app/providers/auth_provider.dart';
import 'package:chat_app/providers/chat_provider.dart';
import 'package:chat_app/screens/login_screen.dart';
import 'package:chat_app/screens/chat_screen.dart';
import 'package:chat_app/screens/users_screen.dart';
import 'package:chat_app/screens/profile_screen.dart';
import 'package:chat_app/models/conversation_model.dart';
import 'package:chat_app/utils/theme.dart';
import 'package:chat_app/utils/time_utils.dart';
import 'package:chat_app/config/app_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late ChatProvider _chatProvider;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _chatProvider = ChatProvider(
          authProvider.apiService, authProvider.socketService);
      _chatProvider.initSocketListeners(authProvider.user!.id);
      _chatProvider.loadConversations();
      _chatProvider.loadUsers();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _chatProvider.removeSocketListeners();
    super.dispose();
  }

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _chatProvider,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ChatApp'),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider.value(
                      value: _chatProvider,
                      child: const UsersScreen(),
                    ),
                  ),
                );
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'profile') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ProfileScreen()),
                  );
                } else if (value == 'logout') {
                  _logout();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person, color: Colors.black54),
                      SizedBox(width: 8),
                      Text('Profile'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.black54),
                      SizedBox(width: 8),
                      Text('Logout'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: Consumer<ChatProvider>(
          builder: (context, chatProvider, _) {
            if (chatProvider.conversations.isEmpty && !chatProvider.isLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No conversations yet',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the button below to start chatting',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => chatProvider.loadConversations(),
              child: ListView.builder(
                itemCount: chatProvider.conversations.length,
                itemBuilder: (context, index) {
                  final conversation = chatProvider.conversations[index];
                  return _buildConversationTile(conversation, chatProvider);
                },
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: _chatProvider,
                  child: const UsersScreen(),
                ),
              ),
            );
          },
          child: const Icon(Icons.chat),
        ),
      ),
    );
  }

  Widget _buildConversationTile(
      ConversationModel conversation, ChatProvider chatProvider) {
    final user = conversation.user;
    final isOnline = chatProvider.isUserOnline(user.id);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return ListTile(
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
            backgroundImage: user.profileImage.isNotEmpty
                ? NetworkImage(
                    '${AppConfig.uploadsUrl}/${user.profileImage.split('/').last}')
                : null,
            child: user.profileImage.isEmpty
                ? Text(
                    user.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  )
                : null,
          ),
          if (isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: AppTheme.onlineColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
      title: Text(
        user.name,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Row(
        children: [
          if (conversation.lastMessage.senderId == authProvider.user!.id)
            Icon(
              conversation.lastMessage.seen
                  ? Icons.done_all
                  : Icons.done,
              size: 16,
              color: conversation.lastMessage.seen
                  ? Colors.blue
                  : Colors.grey,
            ),
          if (conversation.lastMessage.senderId == authProvider.user!.id)
            const SizedBox(width: 4),
          Expanded(
            child: Text(
              conversation.lastMessage.type == 'image'
                  ? '📷 Photo'
                  : conversation.lastMessage.message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: conversation.unreadCount > 0
                    ? Colors.black87
                    : Colors.grey[600],
                fontWeight: conversation.unreadCount > 0
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            TimeUtils.formatMessageTime(conversation.lastMessage.createdAt),
            style: TextStyle(
              fontSize: 12,
              color: conversation.unreadCount > 0
                  ? AppTheme.accentColor
                  : Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          if (conversation.unreadCount > 0)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppTheme.unreadBadgeColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                conversation.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: _chatProvider,
              child: ChatScreen(user: user),
            ),
          ),
        );
      },
    );
  }
}
