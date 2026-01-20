import 'package:flutter/material.dart';
import 'dart:ui'; // Required for BackdropFilter
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  bool isWhisking = false; // Track AI loading state

  // Milk Tea Colors
  final Color teaDark = Color(0xFF8B5E3C); // Rich Brown/Boba color
  final Color teaLight = Color(0xFFE6CCB2); // Milk Tea Tan
  final Color teaCream = Color(0xFFF5EBE0); // Creamy background

  // Custom Font Style (System Font)
  final String zenFont = 'Georgia';

  void addMessage(String text, bool isUser) {
    setState(() {
      messages.add(ChatMessage(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0.0, // Since we use reverse: true, 0.0 is the bottom
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> handleSend(String text) async {
    addMessage(text, true);

    setState(() {
      isWhisking = true;
    });

    try {
      final aiResponse = await GeminiService.sendMessage(text);
      addMessage(aiResponse, false);
    } catch (e) {
      addMessage('❌ The boba is stuck: $e', false);
    } finally {
      setState(() {
        isWhisking = false;
      });
    }
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: teaCream,
        title: Text('New Order?', style: TextStyle(fontFamily: zenFont, color: teaDark)),
        content: Text('This will clear your current conversation.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: teaDark))),
          TextButton(
              onPressed: () {
                setState(() => messages.clear());
                Navigator.pop(context);
              },
              child: Text('Clear', style: TextStyle(color: Colors.redAccent))
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: teaCream,
      appBar: AppBar(
        backgroundColor: teaDark,
        elevation: 0,
        centerTitle: true,
        // Cute Milk Tea Logo
        leading: Icon(Icons.local_cafe, color: teaLight),
        title: Text(
          'BOBA CHAT',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontFamily: zenFont,
            letterSpacing: 2.0,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: teaLight),
            onPressed: _clearChat,
            tooltip: 'Clear Conversation',
          )
        ],
      ),
      body: Stack(
        children: [
          // Background Aesthetic Decal (Boba Bubbles)
          Positioned(
            top: 40,
            right: -50,
            child: Icon(Icons.bubble_chart, size: 300, color: teaLight.withOpacity(0.3)),
          ),

          Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  controller: scrollController,
                  reverse: true,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return MessageBubble(
                      message: messages[messages.length - 1 - index],
                    );
                  },
                ),
              ),

              if (isWhisking)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _WhiskingIndicator(font: zenFont, color: teaDark),
                ),

              // Glassmorphic Input Bar
              ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      border: Border(top: BorderSide(color: teaLight.withOpacity(0.5))),
                    ),
                    child: SafeArea(child: InputBar(onSendMessage: handleSend)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(seconds: 2),
            builder: (context, double value, child) {
              return Opacity(
                opacity: value,
                child: Icon(Icons.icecream_outlined, size: 80, color: teaDark.withOpacity(0.4)),
              );
            },
          ),
          SizedBox(height: 16),
          Text(
            'Order your first thoughts...',
            style: TextStyle(
                fontFamily: zenFont,
                fontStyle: FontStyle.italic,
                fontSize: 18,
                color: teaDark.withOpacity(0.6)
            ),
          ),
        ],
      ),
    );
  }
}

// Unique Animated Loading Indicator
class _WhiskingIndicator extends StatelessWidget {
  final String font;
  final Color color;
  _WhiskingIndicator({required this.font, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
        SizedBox(width: 10),
        Text(
          'Shaking the milk tea...',
          style: TextStyle(fontFamily: font, fontSize: 12, color: color),
        ),
      ],
    );
  }
}