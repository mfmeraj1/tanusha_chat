import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:tanusha_chat/models/message.dart';
import 'package:tanusha_chat/widgets/message_bubble.dart';
import 'package:tanusha_chat/screens/calendar_screen.dart';
import 'package:tanusha_chat/screens/settings_screen.dart';
import 'package:tanusha_chat/services/ai_service.dart';
import 'package:tanusha_chat/services/cipher_service.dart';
import 'package:tanusha_chat/services/tts_service.dart';
import 'package:tanusha_chat/theme/app_theme.dart';
import 'package:tanusha_chat/services/persistence_service.dart';
import 'package:tanusha_chat/services/gemma_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatScreen extends StatefulWidget {
  final bool isFirebaseAvailable;
  
  const ChatScreen({
    Key? key, 
    this.isFirebaseAvailable = false
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final String _mySenderId = "User_${DateTime.now().millisecondsSinceEpoch % 1000}";
  bool _showEmojiPicker = false;
  bool _isAiMode = true; // Auto-Enable AI Mode 🤖
  bool _isVoiceOn = true; // Voice/Speech Toggle Default ON
  
  List<Message> _localMessages = [];
  
  // State for Background
  String _backgroundImageStr = "assets/background.png";

  @override
  void initState() {
    super.initState();
    TtsService.init(); // Initialize Text-To-Speech
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    List<Message> loaded = await PersistenceService.loadMessages();
    final prefs = await SharedPreferences.getInstance();
    
    setState(() {
      _localMessages = loaded;
      _localMessages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      // Load Background
      _backgroundImageStr = prefs.getString('chat_background') ?? "assets/background.png";
    });
  }

  bool _isTyping = false; // Typing Indicator State

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    String originalText = _controller.text;
    String encryptedText = CipherService.encrypt(originalText);
    
    Message newMessage = Message(
      id: DateTime.now().toString(),
      text: encryptedText,
      senderId: _mySenderId,
      timestamp: DateTime.now(),
    );

    setState(() {
      _localMessages.insert(0, newMessage);
      if (_isAiMode) _isTyping = true; // Start Typing
    });
    _controller.clear();
    PersistenceService.saveMessages(_localMessages);
    
    // --- AI RESPONSE LOGIC ---
    if (_isAiMode) {
       // Wait for AI Response
       String responseText = await AiService.getResponse(originalText);
       
       Message aiMessage = Message(
          id: DateTime.now().toString(),
          text: CipherService.encrypt(responseText),
          senderId: "Tanusha_AI",
          timestamp: DateTime.now(),
       );

       if (mounted) {
         setState(() {
            _isTyping = false; // Stop Typing
            _localMessages.insert(0, aiMessage);
         });
         PersistenceService.saveMessages(_localMessages);
         
         // Speak if voice is on
         if (_isVoiceOn) {
            TtsService.speak(responseText);
         }
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine Decoration based on preference
    BoxDecoration bgDecoration;
    if (_backgroundImageStr.startsWith("assets/")) {
       bgDecoration = BoxDecoration(
          image: DecorationImage(
            image: AssetImage(_backgroundImageStr),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
          ),
       );
    } else {
       // It's a color
       Color bgColor = Colors.black;
       if (_backgroundImageStr == "blue") bgColor = Color(0xFF0D1b2a);
       if (_backgroundImageStr == "purple") bgColor = Color(0xFF1a0b2e);
       if (_backgroundImageStr == "black") bgColor = Colors.black;
       
       bgDecoration = BoxDecoration(color: bgColor);
    }

    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            // Secret Debug Tap?
          },
          child: Row(
            children: [
               CircleAvatar(
                 backgroundColor: Colors.purpleAccent,
                 child: Icon(Icons.smart_toy, color: Colors.white),
                 radius: 16,
               ),
               SizedBox(width: 8),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text("Tanusha AI", style: TextStyle(fontSize: 16)),
                   StreamBuilder<String>(
                      stream: GemmaService.onProgress,
                      builder: (ctx, snap) {
                         if (snap.hasData && snap.data!.isNotEmpty) {
                            return Text(snap.data!, style: TextStyle(fontSize: 10, color: Colors.greenAccent));
                         }
                         return Text(_isAiMode ? "Online 🟢" : "Offline 🔴", style: TextStyle(fontSize: 10, color: Colors.white70));
                      },
                   )
                 ],
               )
            ],
          ),
        ),
        centerTitle: false,
        backgroundColor: AppTheme.surface.withOpacity(0.8),
        actions: [
          // Voice Toggle
          IconButton(
            icon: Icon(_isVoiceOn ? Icons.volume_up : Icons.volume_off_outlined, 
              color: _isVoiceOn ? AppTheme.accentColor : Colors.white70),
            tooltip: "Toggle Voice",
            onPressed: () {
              setState(() {
                _isVoiceOn = !_isVoiceOn;
                if (!_isVoiceOn) TtsService.stop(); // Stop speaking if turned off
              });
              ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(_isVoiceOn ? "Voice Mode ON 🗣️" : "Voice Mode OFF 🔇"), duration: Duration(seconds: 1)),
              );
            },
          ),
          // AI Toggle
          IconButton(
            icon: Icon(Icons.psychology, color: _isAiMode ? AppTheme.accentColor : Colors.white),
            tooltip: "Toggle AI Companion",
            onPressed: () {
               setState(() {
                 _isAiMode = !_isAiMode;
               });
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(_isAiMode ? "AI Companion Connected" : "AI Disconnected"), duration: Duration(seconds: 1)),
               );
            },
          ),
          IconButton(
            icon: Icon(Icons.calendar_month),
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarScreen()));
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () async {
               await Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen()));
               // RELOAD SETTINGS ON RETURN
               _loadMessages(); 
            },
          ),
        ],
      ),
      body: Container(
        decoration: bgDecoration,
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                itemCount: _localMessages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                   if (_isTyping && index == 0) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.surface.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                               SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentColor)),
                               SizedBox(width: 8),
                               Text("Thinking...", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                   }
                   
                   // Adjust index if typing indicator is present
                   int msgIndex = _isTyping ? index - 1 : index;
                   return MessageBubble(
                      message: _localMessages[msgIndex],
                      isMe: _localMessages[msgIndex].senderId == _mySenderId,
                    );
                },
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppTheme.surface.withOpacity(0.9),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.emoji_emotions_outlined, color: AppTheme.accentColor),
                          onPressed: () {
                            setState(() {
                              _showEmojiPicker = !_showEmojiPicker;
                              if (_showEmojiPicker) FocusScope.of(context).unfocus();
                            });
                          },
                        ),
                        Expanded(
                          child: TextField(
                            enabled: true, // Explicitly enable
                            controller: _controller,
                            style: TextStyle(color: Colors.white),
                            onTap: () {
                               if (_showEmojiPicker) setState(() => _showEmojiPicker = false);
                            },
                            decoration: InputDecoration(
                              hintText: _isAiMode ? "Talk to Tanusha AI..." : "Type message...",
                              filled: true,
                              fillColor: Colors.grey[900], // Dark background for input
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: _isAiMode ? Colors.pinkAccent : AppTheme.accentColor,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(Icons.send, color: Colors.black),
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
                    ),
                    if (_showEmojiPicker)
                    SizedBox(
                      height: 250,
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) {
                            _controller.text = _controller.text + emoji.emoji;
                        },
                        config: Config(
                            height: 256,
                            checkPlatformCompatibility: true,
                            viewOrderConfig: const ViewOrderConfig(),
                            emojiViewConfig: EmojiViewConfig(
                              backgroundColor: AppTheme.surface,
                              columns: 7,
                              emojiSizeMax: 28 * (foundation.defaultTargetPlatform == TargetPlatform.iOS ? 1.20 : 1.0),
                            ),
                            skinToneConfig: const SkinToneConfig(),
                            categoryViewConfig: const CategoryViewConfig(),
                            bottomActionBarConfig: const BottomActionBarConfig(),
                            searchViewConfig: const SearchViewConfig(),
                        ),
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
