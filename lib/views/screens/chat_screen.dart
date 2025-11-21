import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/chat_controller.dart';
import 'package:flutter_application_1/models/chat_model.dart';
import 'package:flutter_application_1/views/screens/colors/app_colors.dart';
import 'package:get/get.dart';
// import '../controllers/chat_controller.dart';
// import '../models/chat_model.dart';
// import '../utils/colors.dart';

class ChatScreen extends StatelessWidget {
  ChatScreen({super.key});

  final ChatController _controller = Get.put(ChatController());
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kisan Konnect"),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (_controller.messages.isEmpty) {
                return const Center(child: Text('Start chatting...'));
              }
              return ListView.builder(
                controller: _scrollController,
                itemCount: _controller.messages.length,
                itemBuilder: (context, index) {
                  final ChatMessage msg = _controller.messages[index];
                  return _buildMessageTile(msg);
                },
              );
            }),
          ),
          Obx(() => _controller.isTyping.value
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(width: 10),
                      Text('AI is typing...')
                    ],
                  ),
                )
              : const SizedBox.shrink()),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageTile(ChatMessage msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.primaryGreen : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12),
        child: Text(
          msg.message,
          style: TextStyle(
            color: msg.isUser ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Type your message...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (text) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() => CircleAvatar(
                backgroundColor: _controller.isListening.value
                    ? Colors.red
                    : AppColors.primaryGreen,
                child: IconButton(
                  icon: Icon(
                    _controller.isListening.value ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                  ),
                  onPressed: () async {
                    if (_controller.isListening.value) {
                      await _controller.stopListening();
                    } else {
                      await _controller.startListening();
                    }
                  },
                ),
              )),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: AppColors.primaryGreen,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _controller.sendMessage(text);
    _textController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }
}
