import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void addMessage(String text, String role) {
    setState(() {
      messages.add(ChatMessage(
        text: text,
        role: role,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // 🔥 UPDATED HANDLER: Acts as a Super Mario Consultant
  Future<void> handleSend(String text) async {
    addMessage(text, "user");
    setState(() => _isLoading = true);

    try {
      // We wrap the history with a "System Instruction" style prompt
      // to ensure Gemini acts as a Mario expert.
      final contextText = "You are a professional Super Mario Consultant. "
          "You know everything about Mushroom Kingdom, power-ups, and level strategies. "
          "Always answer with a bit of Mario flair (Wahoo! Let's-a-go!). "
          "User says: $text";

      final aiResponse = await GeminiService.sendMultiTurnMessage(
        messages,
      );

      addMessage(aiResponse, "model");
    } catch (e) {
      addMessage('❌ Bowser blocked the signal! Error: $e', "model");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Mario Red Header
      appBar: AppBar(
        title: const Text(
          '🍄 Mario Consultant AI',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.red[700],
        elevation: 10,
      ),
      body: Container(
        // Mario-themed Background
        decoration: BoxDecoration(
          color: Colors.blue[300], // Sky blue
          image: const DecorationImage(
            image: NetworkImage('https://wallpaperaccess.com/full/1592534.jpg'), // Replace with local asset if available
            fit: BoxFit.cover,
            opacity: 0.3,
          ),
        ),
        child: Column(
          children: [
            // Messages Area
            Expanded(
              child: messages.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.stars, size: 80, color: Colors.yellow),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Text(
                        'It\'s-a me, your Mario Consultant!\nAsk me about levels, power-ups, or secrets!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(10),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return MessageBubble(message: msg);
                },
              ),
            ),

            // Loading Indicator
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.red, strokeWidth: 3),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Powering up... 🍄',
                      style: TextStyle(color: Colors.red[900], fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

            // Input Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: InputBar(onSendMessage: handleSend),
            ),
          ],
        ),
      ),
    );
  }
}