import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/chat_message.dart';

class MessageBubble extends StatefulWidget {
  final ChatMessage message;

  const MessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  _MessageBubbleState createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    });
  }

  void _speak() async {
    if (widget.message.text.isNotEmpty) {
      setState(() {
        _isPlaying = true;
      });
      // Explicitly set the language to Filipino (Philippines)
      await _flutterTts.setLanguage("fil-PH");
      await _flutterTts.speak(widget.message.text);
    }
  }

  void _stop() async {
    await _flutterTts.stop();
    setState(() {
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.message.role == 'user'
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: widget.message.role == 'user'
              ? Colors.blue[300]
              : Colors.green[100],
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.message.imageUrl != null)
              Image.network(
                widget.message.imageUrl!,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                },
              ),
            if (widget.message.text.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(widget.message.text, style: const TextStyle(fontSize: 16)),
                  ),
                  if (widget.message.role != 'user')
                    IconButton(
                      icon: Icon(_isPlaying ? Icons.stop : Icons.volume_up),
                      onPressed: _isPlaying ? _stop : _speak,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}
