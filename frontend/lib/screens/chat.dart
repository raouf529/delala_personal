import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../src/generated/l10n/app_localizations.dart';
import 'package:project/data/models/chat_model.dart';
import 'package:project/data/models/message_model.dart';
import 'package:project/data/models/user_model.dart';
import 'package:project/cubits/chat/chat_cubit.dart';
import 'package:project/screens/messages.dart';
import 'package:project/screens/login.dart';
import 'package:project/widgets/navbar.dart';
import '../cubits/auth/auth_cubit.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  String _formatTime(String? sentAt) {
    if (sentAt == null) return '';
    
    try {
      final dateTime = DateTime.parse(sentAt);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays < 7) {
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        return days[dateTime.weekday - 1];
      } else {
        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        return '${months[dateTime.month - 1]} ${dateTime.day}';
      }
    } catch (e) {
      return '';
    }
  }

  List<Map<String, dynamic>> _getContactsList(dynamic contactsData) {
    if (contactsData is List<Map<String, dynamic>>) {
      return contactsData;
    } else if (contactsData is List) {
      return contactsData.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  Chat? _getChat(dynamic contactData) {
    if (contactData is Map<String, dynamic>) {
      final chat = contactData['chat'];
      if (chat is Chat) return chat;
    }
    return null;
  }

  User? _getContact(dynamic contactData) {
    if (contactData is Map<String, dynamic>) {
      final contact = contactData['contact'];
      if (contact is User) return contact;
    }
    return null;
  }

  Message? _getLastMessage(dynamic contactData) {
    if (contactData is Map<String, dynamic>) {
      final lastMessage = contactData['lastMessage'];
      if (lastMessage is Message) return lastMessage;
    }
    return null;
  }

  int _getUnreadCount(dynamic contactData) {
    if (contactData is Map<String, dynamic>) {
      final unreadCount = contactData['unreadCount'];
      if (unreadCount is int) return unreadCount;
    }
    return 0;
  }

  Widget _buildGuestMessage(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)!.pleaseLogInFirst,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.pleaseLogInFirst,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                AppLocalizations.of(context)!.pleaseLogInFirst,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthCubit>().currentUserId;

    // Check if user is logged in
    if (userId == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFC107),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.messages,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
        ),
        body: _buildGuestMessage(context),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: 3,
          context: context,
          userId: null,
        ),
      );
    }

    return BlocProvider(
      create: (context) => ChatCubit()..loadChat(userId),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFC107),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            AppLocalizations.of(context)!.messages,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () {
                context.read<ChatCubit>().refreshChats(userId);
              },
            ),
          ],
        ),
        body: BlocConsumer<ChatCubit, Map<String, dynamic>>(
          listener: (context, state) {},
          builder: (context, state) {
            final stateStatus = state['state'] as String? ?? 'loading';
            final contactsData = state['contacts'];
            final message = state['message'] as String? ?? '';
            
            final contacts = _getContactsList(contactsData);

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
                      message.isNotEmpty ? message : 'an error occured',
                      style: const TextStyle(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<ChatCubit>().loadChat(userId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                      ),
                      child: Text(AppLocalizations.of(context)!.pleaseLogInFirst),
                    ),
                  ],
                ),
              );
            }

            if (contacts.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  await context.read<ChatCubit>().refreshChats(userId);
                },
                color: const Color(0xFFFFC107),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)!.messages,
                            style: const TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await context.read<ChatCubit>().refreshChats(userId);
              },
              color: const Color(0xFFFFC107),
              child: ListView.builder(
                itemCount: contacts.length,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemBuilder: (context, index) {
                  final contactData = contacts[index];
                  
                  final chat = _getChat(contactData);
                  final contact = _getContact(contactData);
                  final lastMessage = _getLastMessage(contactData);
                  final unreadCount = _getUnreadCount(contactData);

                  if (chat == null || 
                      contact == null || 
                      lastMessage == null || 
                      chat.chatId == null || 
                      contact.userId == null) {
                    return const SizedBox.shrink();
                  }

                  final hasAttachment = lastMessage.messageType == 'file' || lastMessage.messageType == 'image';
                  final displayText = lastMessage.text ?? (hasAttachment ? lastMessage.filePath ?? '' : '');

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailPage(
                            chatId: chat.chatId!,
                            userId: userId,
                            otherUserId: contact.userId!,
                            otherUserName: contact.userName,
                            otherUserAvatar: contact.profilePhoto ?? '',
                          ),
                        ),
                      ).then((_) {
                        context.read<ChatCubit>().refreshChats(userId);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: contact.profilePhoto != null && contact.profilePhoto!.isNotEmpty
                                ? NetworkImage(contact.profilePhoto!)
                                : null,
                            backgroundColor: Colors.grey[200],
                            child: contact.profilePhoto == null || contact.profilePhoto!.isEmpty
                                ? Text(
                                    contact.userName.isNotEmpty 
                                        ? contact.userName[0].toUpperCase() 
                                        : '?',
                                    style: const TextStyle(fontSize: 24),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  contact.userName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    if (hasAttachment)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 4),
                                        child: Icon(
                                          Icons.attach_file,
                                          size: 14,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    Expanded(
                                      child: Text(
                                        displayText,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: hasAttachment
                                              ? const Color(0xFFFFC107)
                                              : Colors.grey[600],
                                          fontWeight: lastMessage.isRead
                                              ? FontWeight.normal
                                              : FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  if (lastMessage.isRead)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Icon(
                                        Icons.done_all,
                                        size: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  Text(
                                    _formatTime(lastMessage.sentAt),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              if (unreadCount > 0)
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFC107),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    unreadCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: 3,
          context: context,
          userId: userId,
        ),
      ),
    );
  }
}
