import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tanusha_chat/models/message.dart';
import 'package:tanusha_chat/services/cipher_service.dart';
import 'package:tanusha_chat/theme/app_theme.dart';

class MessageBubble extends StatefulWidget {
  final Message message;
  final bool isMe;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.isMe,
  }) : super(key: key);

  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _isDecrypted = false;

  void _handleTap() {
    if (_isDecrypted) {
      setState(() {
        _isDecrypted = false;
      });
      return;
    }

    _showPinDialog();
  }

  void _showPinDialog() {
    TextEditingController _pinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text('Enter PIN to Decrypt', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              counterText: "",
              hintText: "PIN",
            ),
            obscureText: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                bool isValid = await CipherService.validatePin(_pinController.text);
                if (!mounted) return;
                
                if (isValid) {
                  setState(() {
                    _isDecrypted = true;
                  });
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Incorrect PIN')),
                  );
                }
              },
              child: Text('Decrypt'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String displayText = _isDecrypted 
        ? CipherService.decrypt(widget.message.text) 
        : widget.message.text;

    return Align(
      alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: _handleTap,
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: displayText));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Message copied to clipboard! 📋")),
          );
        },
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: EdgeInsets.all(12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: widget.isMe ? AppTheme.primaryColor.withOpacity(0.8) : AppTheme.surface.withOpacity(0.9),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: widget.isMe ? Radius.circular(16) : Radius.circular(0),
              bottomRight: widget.isMe ? Radius.circular(0) : Radius.circular(16),
            ),
            border: Border.all(
              color: widget.isMe ? Colors.transparent : AppTheme.accentColor.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isMe)
                Text(
                  widget.message.senderId,
                  style: TextStyle(
                    color: AppTheme.accentColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              SizedBox(height: 4),
              SelectableText(
                displayText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: _isDecrypted ? null : 'Courier', 
                ),
              ),
              if (!_isDecrypted)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock, size: 10, color: Colors.white54),
                      SizedBox(width: 4),
                      Text("Tap to decrypt", style: TextStyle(fontSize: 9, color: Colors.white54)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
