import 'package:advanced_mobile_ia_assistant/controller/geminiService.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class OverlayEntryWidget extends StatefulWidget {
  @override
  _OverlayEntryWidgetState createState() => _OverlayEntryWidgetState();
}

class _OverlayEntryWidgetState extends State<OverlayEntryWidget> {
  bool isExpanded = false;
  bool isLoading = false;
  List<Message> messages = [];
  TextEditingController messageController = TextEditingController();
  ScrollController scrollController = ScrollController();
  FlutterTts tts = FlutterTts();
  FocusNode textFieldFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _initializeTts();
    _addWelcomeMessage();
  }

  void _initializeTts() async {
    await tts.setLanguage("fr-FR");
    await tts.setSpeechRate(0.8);
    await tts.setVolume(0.8);
    await tts.setPitch(1.0);
  }

  void _addWelcomeMessage() {
    setState(() {
      messages.add(Message(
        text:
            "Bonjour ! Je suis Eunice, votre assistant IA. Comment puis-je vous aider aujourd'hui ?",
        isUser: false,
      ));
    });
  }

  void _toggleExpanded() async {
    setState(() {
      isExpanded = !isExpanded;
    });

    // Redimensionner l'overlay selon l'état
    if (isExpanded) {
      await FlutterOverlayWindow.resizeOverlay(400, 700, true);
    } else {
      await FlutterOverlayWindow.resizeOverlay(60, 60, true);
      // Fermer le clavier quand on réduit
      FocusScope.of(context).unfocus();
    }
  }

  void _sendMessage() async {
    if (messageController.text.trim().isEmpty || isLoading) return;

    final userMessage = messageController.text.trim();
    messageController.clear();

    setState(() {
      messages.add(Message(text: userMessage, isUser: true));
      isLoading = true;
    });

    _scrollToBottom();

    try {
      final response = await GeminiService.sendMessage(userMessage);

      setState(() {
        messages.add(Message(text: response, isUser: false));
        isLoading = false;
      });

      // Lecture de la réponse
      await tts.speak(response);
    } catch (e) {
      setState(() {
        messages.add(Message(
          text: "Désolé, une erreur s'est produite : $e",
          isUser: false,
        ));
        isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _closeOverlay() {
    FlutterOverlayWindow.closeOverlay();
  }

  void _focusTextField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (textFieldFocusNode.canRequestFocus) {
        textFieldFocusNode.requestFocus();
        // Force l'affichage du clavier
        SystemChannels.textInput.invokeMethod('TextInput.show');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isExpanded ? null : _toggleExpanded,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isExpanded ? Colors.white : Colors.blue,
          borderRadius: BorderRadius.circular(isExpanded ? 20 : 30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: isExpanded ? _buildExpandedView() : _buildCollapsedView(),
      ),
    );
  }

  Widget _buildCollapsedView() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.chat_bubble,
        color: Colors.white,
        size: 30,
      ),
    );
  }

  Widget _buildExpandedView() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true, // Important pour le clavier
      body: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.smart_toy, color: Colors.white, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Assistant Eunice',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _toggleExpanded,
                  icon: Icon(Icons.minimize, color: Colors.white, size: 20),
                ),
                IconButton(
                  onPressed: _closeOverlay,
                  icon: Icon(Icons.close, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: Container(
              padding: EdgeInsets.all(8),
              child: ListView.builder(
                controller: scrollController,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  return _buildMessageBubble(message);
                },
              ),
            ),
          ),

          // Loading indicator
          if (isLoading)
            Container(
              padding: EdgeInsets.all(8),
              child: Row(
                children: [
                  SizedBox(width: 50),
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Eunice réfléchit...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Input
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      focusNode: textFieldFocusNode,
                      decoration: InputDecoration(
                        hintText: 'Tapez votre message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      onTap: () {
                        // S'assurer que le clavier s'affiche
                        _scrollToBottom();
                      },
                      enabled: !isLoading,
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: isLoading ? null : _sendMessage,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isLoading ? Colors.grey : Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: message.isUser ? Colors.blue : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(18),
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    textFieldFocusNode.dispose();
    tts.stop();
    super.dispose();
  }
}
