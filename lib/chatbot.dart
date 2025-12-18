import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart'; // Import the animation package
import 'dart:convert';
import 'package:http/http.dart' as http;


// A simple data model for a chat message
class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class Chatbotpage extends StatefulWidget {
  const Chatbotpage({super.key});

  @override
  State<Chatbotpage> createState() => _ChatbotpageState();
}

class _ChatbotpageState extends State<Chatbotpage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isBotThinking = false;

  // ✅ ADDED: Key for AnimatedList
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  // ✅ ADDED: State for send button animation
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    // Add listener to show/hide send button
    _textController.addListener(() {
      if (_textController.text.isNotEmpty && !_isTyping) {
        setState(() {
          _isTyping = true;
        });
      } else if (_textController.text.isEmpty && _isTyping) {
        setState(() {
          _isTyping = false;
        });
      }
    });

    // Add initial welcome message from the bot
    Future.delayed(const Duration(milliseconds: 500), () {
      _addBotMessage("Hi! I'm JeelBot. How can I help you today?");
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // --- Main Build Method ---
  @override
  Widget build(BuildContext context) {
   return Scaffold(
  body: Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [const Color(0xFFD6EFFF), Colors.white],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    ),
    child: Column(
      children: [
        // ---------- Custom Header (instead of AppBar) ----------
        SafeArea(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Center Title
        const Text(
          "JeelBot",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
           
          ),
        ),

        // Back Button on Left
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios,
              size: 22,
              
            ),
          ),
        ),
      ],
    ),
  ),
),

        // --------------------------------------------------------

        // --- 1. Chat Message List ---
        Expanded(
          child: AnimatedList(
            key: _listKey,
            controller: _scrollController,
            padding: const EdgeInsets.all(16.0),
            initialItemCount: _messages.length,
            itemBuilder: (context, index, animation) {
              return _buildMessageBubble(_messages[index], animation);
            },
          ),
        ),

        // --- 2. Bot typing Indicator ---
        if (_isBotThinking) _buildTypingIndicator(),

        // --- 3. Input Text Field ---
        
        _buildInputArea(),
        Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _suggestionChip("Beginner Yoga"),
            _suggestionChip("Yoga for Stress"),
            _suggestionChip("Surya Namaskar"),
            _suggestionChip("Weight Loss Routine"),
          ],
        ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.2, end: 0),
      ),
    ),
      ],
    ),
  ),
);
  }
String _getYogaResponse(String msg) {
  if (msg.contains("benefit") || msg.contains("why yoga")) {
    return "Yoga improves flexibility, posture, sleep quality, mental calmness and helps reduce stress. It’s one of the best holistic wellness practices!";
  } else if (msg.contains("beginner") || msg.contains("new to yoga")) {
    return "For beginners, start with: \n• Mountain Pose\n• Child’s Pose\n• Cat-Cow Stretch\n• Downward Dog\n• Corpse Pose\n\nDo slow breathing and keep your spine relaxed.";
  } else if (msg.contains("weight") || msg.contains("fat")) {
    return "For weight loss, try: \n🔥 Surya Namaskar (12 rounds)\n🔥 Boat Pose\n🔥 Chair Pose\n🔥 Plank Pose\n\nConsistency matters more than intensity.";
  } else if (msg.contains("stress") || msg.contains("anxiety")) {
    return "To calm the mind: \n🧘‍♂️ 4-7-8 Breathing\n🧘‍♀️ Anulom Vilom\n🌿 Light meditation for 5–10 mins.\nYour breath is your anchor.";
  } else if (msg.contains("best time") || msg.contains("when to do")) {
    return "Best time to do yoga is early morning on an empty stomach — but anytime is okay if you feel relaxed and comfortable.";
  }

  // Default general response
  return "That's lovely! Could you tell me a bit more?\nExample: *Weight loss yoga*, *Yoga for stress*, *Beginner routine*, etc.";
}

  // --- Helper Widgets ---

  /// ✅ EDITED: Builds the chat bubble with an entrance animation
  Widget _buildMessageBubble(ChatMessage message, Animation<double> animation) {
    // Apply a fade and slide transition
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.5), // Start 50% down
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: Align(
          alignment:
              message.isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            padding:
                const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: message.isUser ? Colors.blue[100] : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(message.isUser ? 16 : 0),
                bottomRight: Radius.circular(message.isUser ? 0 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              message.text,
              style: const TextStyle(color: Colors.black87, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  /// ✅ EDITED: Builds the animated "is typing" indicator
  Widget _buildTypingIndicator() {
    // We use flutter_animate to easily create the bouncing dots
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5.0),
          padding:
              const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Bot is typing",
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(width: 5),
              // Bouncing dots animation
              Row(
                children: [
                  _buildDot(0.ms), // Dot 1
                  _buildDot(200.ms), // Dot 2
                  _buildDot(400.ms), // Dot 3
                ],
              )
                  .animate(onPlay: (c) => c.repeat()) // Loop the animation
                  .moveY(
                      begin: 0,
                      end: -4,
                      duration: 600.ms,
                      curve: Curves.easeInOut) // Move up
                  .then()
                  .moveY(
                      begin: -4,
                      end: 0,
                      duration: 600.ms,
                      curve: Curves.easeInOut), // Move down
            ],
          ),
        ),
      ),
    );
  }

  // Helper for the typing indicator dots
  Widget _buildDot(Duration delay) {
    return Animate(
      delay: delay,
      effects: [
        FadeEffect(begin: 0.5, end: 1, duration: 600.ms), // Fade in
        FadeEffect(begin: 1, end: 0.5, duration: 600.ms), // Fade out
      ],
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 6,
        height: 6,
        decoration:
            BoxDecoration(color: Colors.grey[400], shape: BoxShape.circle),
      ),
    );
  }

  /// ✅ EDITED: Builds the new curved text field and animated send button
  Widget _buildInputArea() {
    return Container(
      // This container gives the "floating" effect
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30.0), // Main curve
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _textController,
                  decoration: const InputDecoration(
                    hintText: "Type your message...",
                    border: InputBorder.none, // Hide the default underline
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              // Animated Send Button
              AnimatedScale(
                scale: _isTyping ? 1.0 : 0.0, // Scales in and out
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: IconButton(
                  icon: Icon(Icons.send, color: Colors.blue[600]),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Logic Methods (Updated for AnimatedList) ---

  void _sendMessage() {
    final text = _textController.text;
    if (text.isEmpty) return;

    final newMessage = ChatMessage(text: text, isUser: true);

    // Add to the list and insert into the AnimatedList
    final int index = _messages.length;
    _messages.add(newMessage);
    _listKey.currentState?.insertItem(index);

    _textController.clear();
    _scrollToBottom();
    _startBotResponse(text);
  }

  void _addBotMessage(String text) {
    final newMessage = ChatMessage(text: text, isUser: false);

    // Add to the list and insert into the AnimatedList
    final int index = _messages.length;
    _messages.add(newMessage);
    _listKey.currentState?.insertItem(index);

    _scrollToBottom();
  }

 Future<void> _startBotResponse(String userMessage) async {
  setState(() => _isBotThinking = true);

  // Small delay to look realistic
  await Future.delayed(const Duration(seconds: 1));

  // Local Yoga responses
  String botReply = _getYogaResponse(userMessage.toLowerCase());

  setState(() => _isBotThinking = false);
  _addBotMessage(botReply);
}

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
  Widget _suggestionChip(String text) {
  return Padding(
    padding: const EdgeInsets.only(right: 8,bottom: 4),
    child: GestureDetector(
      onTap: () {
        _textController.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color.fromARGB(182, 232, 239, 243),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    ),
  );
}

}