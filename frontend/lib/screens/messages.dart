// lib/screens/messages.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/data/models/message_model.dart';
import 'package:project/cubits/chat/message_cubit.dart';
import 'package:project/screens/profile.dart';
import 'package:tabler_icons/tabler_icons.dart';


class ChatDetailPage extends StatefulWidget {
  final dynamic chatId; // Can be int or String
  final int? userId;
  final int otherUserId;
  final String otherUserName;
  final String otherUserAvatar;

  const ChatDetailPage({
    super.key,
    required this.chatId,
    required this.userId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserAvatar,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late MessageCubit _messageCubit;

  @override
  void initState() {
    super.initState();
    _messageCubit = MessageCubit();
    // Load messages after a tiny delay to ensure widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messageCubit.loadMessages(widget.chatId, widget.userId);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageCubit.close(); // Properly dispose the BLoC
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final text = _messageController.text.trim();
    _messageController.clear();

    _messageCubit.sendMessage(
      chatId: widget.chatId,
      senderId: widget.userId,
      text: text,
    );

    // Scroll to bottom after sending
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  String _formatTime(String? sentAt) {
    if (sentAt == null) return '';
    try {
      final dateTime = DateTime.parse(sentAt);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(userId: widget.otherUserId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _messageCubit,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFC107),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: InkWell(
            onTap: _navigateToProfile,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: widget.otherUserAvatar.isNotEmpty
                      ? NetworkImage(widget.otherUserAvatar)
                      : null,
                  backgroundColor: Colors.grey[200],
                  child: widget.otherUserAvatar.isEmpty
                      ? Text(
                          widget.otherUserName.isNotEmpty 
                              ? widget.otherUserName[0].toUpperCase() 
                              : '?',
                          style: const TextStyle(fontSize: 16),
                        )
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.otherUserName,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Text(
                        'Tap to view profile',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(TablerIcons.video, color: Colors.black),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(TablerIcons.phone, color: Colors.black),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: BlocConsumer<MessageCubit, Map<String, dynamic>>(
                listener: (context, state) {
                  // Scroll to bottom when new messages arrive
                  final lastUpdate = state['lastUpdate'] as String?;
                  if (lastUpdate != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _scrollToBottom();
                    });
                  }
                },
                builder: (context, state) {
                  final stateStatus = state['state'] as String;
                  final messages = state['messages'] as List<Message>;
                  final errorMessage = state['message'] as String;

                  if (stateStatus == 'loading') {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFC107)),
                      ),
                    );
                  }

                  if (stateStatus == 'error') {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            errorMessage.isNotEmpty ? errorMessage : 'Failed to load messages',
                            style: const TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              _messageCubit.loadMessages(widget.chatId, widget.userId);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC107),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (messages.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No messages yet',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Start the conversation!',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      await _messageCubit.refreshMessages();
                    },
                    color: const Color(0xFFFFC107),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        final isMe = message.senderId == widget.userId;
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Other user's avatar (left side) - clickable
                              if (!isMe) ...[
                                GestureDetector(
                                  onTap: _navigateToProfile,
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundImage: widget.otherUserAvatar.isNotEmpty
                                        ? NetworkImage(widget.otherUserAvatar)
                                        : null,
                                    backgroundColor: Colors.grey[200],
                                    child: widget.otherUserAvatar.isEmpty
                                        ? Text(
                                            widget.otherUserName.isNotEmpty 
                                                ? widget.otherUserName[0].toUpperCase() 
                                                : '?',
                                            style: const TextStyle(fontSize: 14),
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              
                              // Message bubble
                              Flexible(
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isMe ? const Color(0xFFFFC107) : Colors.grey[200],
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(20),
                                      topRight: const Radius.circular(20),
                                      bottomLeft: Radius.circular(isMe ? 20 : 5),
                                      bottomRight: Radius.circular(isMe ? 5 : 20),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Show sender name for other person's messages
                                      if (!isMe) ...[
                                        Text(
                                          widget.otherUserName.split(' ')[0], // First name
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                      ],
                                      
                                      // Message text
                                      Text(
                                        message.text ?? '',
                                        style: TextStyle(
                                          color: isMe ? Colors.white : Colors.black87,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      
                                      // Time and read status
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _formatTime(message.sentAt),
                                            style: TextStyle(
                                              color: isMe ? Colors.white70 : Colors.black54,
                                              fontSize: 11,
                                            ),
                                          ),
                                          if (isMe) ...[
                                            const SizedBox(width: 4),
                                            Icon(
                                              message.isRead ? Icons.done_all : Icons.done,
                                              size: 14,
                                              color: Colors.white70,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            
            // Message input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Emoji button
                    IconButton(
                      icon: const Icon(TablerIcons.mood_smile, color: Colors.grey),
                      onPressed: () {},
                    ),
                    
                    // Text input
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            hintText: 'Type a message',
                            border: InputBorder.none,
                            hintStyle: TextStyle(color: Colors.grey),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    
                    // Attachment button
                    IconButton(
                      icon: const Icon(TablerIcons.paperclip, color: Colors.grey),
                      onPressed: () {},
                    ),
                    
                    // Send button
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFC107),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white, size: 20),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
