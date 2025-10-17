// chat.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../controllers/authController.dart';
import '../models/ChatMessage.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = true.obs;
  late IO.Socket socket;
  final String baseUrl = 'http://127.0.0.1:3000'; // Replace with your API URL

  @override
  void initState() {
    super.initState();
    _initSocket();
    _loadMessages();
  }

  void _initSocket() {
    final authController = Get.find<AuthController>();
    final token = authController.authToken.value;

    socket = IO.io(baseUrl, {
      'transports': ['websocket'],
      'autoConnect': true,
      'auth': {'token': token},
    });

    socket.connect();

    socket.on('connect', (_) {
      print('Connected to server');
      socket.emit('join_user_room', authController.userId.value);
    });

    socket.on('receive_message', (data) {
      final message = ChatMessage.fromJson(data['message']);
      messages.add(message);
    });

    socket.on('disconnect', (_) => print('Disconnected from server'));
  }

  Future<void> _loadMessages() async {
    isLoading(true);
    try {
      // Load conversation with admin
      final authController = Get.find<AuthController>();
      final adminId = 'your-admin-id'; // Replace with actual admin ID

      // Implement API call to load messages
      // Example: final response = await yourApiService.getMessages(authController.userId.value, adminId);
      // messages.assignAll(response.map((json) => ChatMessage.fromJson(json)));

      // For now, adding some dummy data
      messages.assignAll([
        ChatMessage(
          id: '1',
          conversationId: 'conv_1',
          senderId: authController.userId.value,
          senderModel: 'user',
          recipientId: adminId,
          recipientModel: 'admin',
          content: 'Hello, I need help!',
          read: true,
          createdAt: DateTime.now().subtract(Duration(minutes: 10)),
          updatedAt: DateTime.now().subtract(Duration(minutes: 10)),
        ),
        ChatMessage(
          id: '2',
          conversationId: 'conv_1',
          senderId: adminId,
          senderModel: 'admin',
          recipientId: authController.userId.value,
          recipientModel: 'user',
          content: 'How can I help you today?',
          read: true,
          createdAt: DateTime.now().subtract(Duration(minutes: 5)),
          updatedAt: DateTime.now().subtract(Duration(minutes: 5)),
        ),
      ]);
    } catch (e) {
      print('Error loading messages: $e');
    } finally {
      isLoading(false);
    }
  }

  void _sendMessage() {
    if (messageController.text.trim().isEmpty) return;

    final authController = Get.find<AuthController>();
    final adminId = 'your-admin-id'; // Replace with actual admin ID

    // Create a temporary message for immediate UI update
    final tempMessage = ChatMessage(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: 'conv_${authController.userId.value}_$adminId',
      senderId: authController.userId.value,
      senderModel: 'user',
      recipientId: adminId,
      recipientModel: 'admin',
      content: messageController.text.trim(),
      read: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    messages.insert(0, tempMessage);

    socket.emit('send_message', {
      'recipientId': adminId,
      'recipientModel': 'admin',
      'content': messageController.text.trim(),
    });

    messageController.clear();
  }

  @override
  void dispose() {
    socket.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Admin'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              return ListView.builder(
                reverse: true,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final isMe = message.senderId == Get.find<AuthController>().userId.value;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe ? Colors.blue : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.content,
                            style: TextStyle(color: isMe ? Colors.white : Colors.black),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${message.createdAt.hour}:${message.createdAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: isMe ? Colors.white70 : Colors.black54,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}