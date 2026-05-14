import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

// KIIT Brand Colors
const Color kiitDeepPurple = Color(0xFF5E35B1);
const Color kiitLightPurple = Color(0xFF9575CD);
const Color kiitBgGradientStart = Color(0xFF4527A0);
const Color kiitBgGradientEnd = Color(0xFF7E57C2);
const Color kiitWhite = Colors.white;
const Color kiitGray = Color(0xFFF5F5F5);

class AIBotPage extends StatefulWidget {
  const AIBotPage({super.key});

  @override
  State<AIBotPage> createState() => _AIBotPageState();
}

class _AIBotPageState extends State<AIBotPage> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];
  final stt.SpeechToText _speech = stt.SpeechToText();
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();

  bool _isListening = false;
  bool _isLoading = false;
  File? _selectedImage;
  GenerativeModel? _model;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  static const String mitraWelcome =
      "Hello KIITian! I'm **KIIT Mitra**. I can solve PYQs, explain concepts, and guide you through the KIIT campus. How can I help today?";
  
  static const String mitraSystemPrompt = """
  You are KIIT Mitra, an academic expert for KIIT University students. 
  Your primary goal is solving Previous Year Questions (PYQs) and explaining the KIIT syllabus.
  Use Markdown for math formulas and code blocks. Be professional and helpful.
  """;

  @override
  void initState() {
    super.initState();
    _initializeModel();
    _setupAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) => _addWelcomeMessage());
  }

  void _initializeModel() {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
    if (apiKey.isNotEmpty) {
      // Switched to Flash-Lite for better free tier limits
      _model = GenerativeModel(model: "gemini-2.5-flash-lite", apiKey: apiKey);
    }
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  void _addWelcomeMessage() {
    if (!mounted) return;
    setState(() => messages.add({"role": "bot", "text": mitraWelcome}));
  }

  Future<void> _sendMessage({bool isImage = false}) async {
    if (!mounted || _model == null) return;
    if (!isImage && _controller.text.trim().isEmpty) return;

    final userText = _controller.text.trim();
    Uint8List? imageBytes;
    if (isImage && _selectedImage != null) {
      imageBytes = await _selectedImage!.readAsBytes();
    }

    setState(() {
      messages.add({
        "role": "user",
        "text": userText.isEmpty ? "📸 [Image Uploaded]" : userText,
      });
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final List<Part> parts = [
        TextPart(mitraSystemPrompt),
        TextPart(userText.isEmpty ? "Analyze this image." : userText),
      ];
      if (imageBytes != null) {
        parts.add(DataPart('image/jpeg', imageBytes));
      }

      final response = await _model!.generateContent([Content.multi(parts)]);
      setState(() {
        messages.add({
          "role": "bot",
          "text": response.text ?? "⚠️ No response from KIIT Mitra.",
        });
      });
    } catch (e) {
      setState(() => messages.add({"role": "bot", "text": "❌ Error: $e"}));
    } finally {
      setState(() {
        _isLoading = false;
        _selectedImage = null;
      });
      _scrollToBottom();
    }
  }

  void _listenVoice() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (res) => setState(() => _controller.text = res.recognizedWords));
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Original UI (will be blurred)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [kiitBgGradientStart, kiitBgGradientEnd],
              ),
            ),
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: kiitWhite,
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
                    ),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(scale: _scaleAnimation, child: _buildChatArea()),
                    ),
                  ),
                ),
                _buildInputArea(),
              ],
            ),
          ),
          
          // Coming Soon Overlay with Blur
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
            child: Container(
              color: Colors.black.withOpacity(0.1),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: kiitWhite.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: kiitDeepPurple.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.rocket_launch,
                            size: 80,
                            color: kiitDeepPurple,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "COMING SOON",
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: kiitDeepPurple,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "KIIT Mitra is being prepared\nfor you!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.only(top: 50, left: 10, right: 20, bottom: 20),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back, color: kiitWhite), onPressed: () => Navigator.pop(context)),
          const CircleAvatar(backgroundColor: kiitWhite, child: Icon(Icons.school, color: kiitDeepPurple)),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("KIIT MITRA", style: TextStyle(color: kiitWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                Text("AI PYQ Tutor", style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.delete_sweep, color: kiitWhite), onPressed: () => setState(() => messages.clear())),
        ],
      ),
    );
  }

  Widget _buildChatArea() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              return _buildBubble(msg["text"]!, msg["role"] == "user");
            },
          ),
        ),
        if (_isLoading) _buildTypingIndicator(),
      ],
    );
  }

  Widget _buildBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser ? kiitDeepPurple : kiitGray,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isUser ? 15 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 15),
          ),
        ),
        child: MarkdownBody(
          data: text,
          styleSheet: MarkdownStyleSheet(p: TextStyle(color: isUser ? kiitWhite : Colors.black87)),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: kiitDeepPurple)),
          SizedBox(width: 8),
          Text("Mitra is thinking...", style: TextStyle(fontSize: 12, color: kiitDeepPurple)),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      color: kiitWhite,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        children: [
          IconButton(icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: kiitDeepPurple), onPressed: _listenVoice),
          IconButton(
            icon: const Icon(Icons.camera_alt, color: kiitDeepPurple),
            onPressed: () async {
              final f = await _picker.pickImage(source: ImageSource.gallery);
              if (f != null) {
                setState(() => _selectedImage = File(f.path));
                _sendMessage(isImage: true);
              }
            },
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Ask KIIT Mitra...",
                filled: true,
                fillColor: kiitGray,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.send, color: kiitDeepPurple), onPressed: () => _sendMessage()),
        ],
      ),
    );
  }
}


// import 'dart:convert';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';

// // KIIT Brand Colors
// const Color kiitDeepPurple = Color(0xFF5E35B1);
// const Color kiitLightPurple = Color(0xFF9575CD);
// const Color kiitBgGradientStart = Color(0xFF4527A0);
// const Color kiitBgGradientEnd = Color(0xFF7E57C2);
// const Color kiitWhite = Colors.white;
// const Color kiitGray = Color(0xFFF5F5F5);

// class AIBotPage extends StatefulWidget {
//   const AIBotPage({super.key});

//   @override
//   State<AIBotPage> createState() => _AIBotPageState();
// }

// class _AIBotPageState extends State<AIBotPage> with TickerProviderStateMixin {
//   final TextEditingController _controller = TextEditingController();
//   final List<Map<String, String>> messages = [];
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final ImagePicker _picker = ImagePicker();
//   final ScrollController _scrollController = ScrollController();

//   bool _isListening = false;
//   bool _isLoading = false;
//   File? _selectedImage;
//   GenerativeModel? _model;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _scaleAnimation;

//   static const String mitraWelcome =
//       "Hello KIITian! I'm **KIIT Mitra**. I can solve PYQs, explain concepts, and guide you through the KIIT campus. How can I help today?";
  
//   static const String mitraSystemPrompt = """
//   You are KIIT Mitra, an academic expert for KIIT University students. 
//   Your primary goal is solving Previous Year Questions (PYQs) and explaining the KIIT syllabus.
//   Use Markdown for math formulas and code blocks. Be professional and helpful.
//   """;

//   @override
//   void initState() {
//     super.initState();
//     _initializeModel();
//     _setupAnimations();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _addWelcomeMessage());
//   }

//   void _initializeModel() {
//     final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
//     if (apiKey.isNotEmpty) {
//       // Switched to Flash-Lite for better free tier limits
//       _model = GenerativeModel(model: "gemini-2.5-flash-lite", apiKey: apiKey);
//     }
//   }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//     _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
//     );
//     _animationController.forward();
//   }

//   void _addWelcomeMessage() {
//     if (!mounted) return;
//     setState(() => messages.add({"role": "bot", "text": mitraWelcome}));
//   }

//   Future<void> _sendMessage({bool isImage = false}) async {
//     if (!mounted || _model == null) return;
//     if (!isImage && _controller.text.trim().isEmpty) return;

//     final userText = _controller.text.trim();
//     Uint8List? imageBytes;
//     if (isImage && _selectedImage != null) {
//       imageBytes = await _selectedImage!.readAsBytes();
//     }

//     setState(() {
//       messages.add({
//         "role": "user",
//         "text": userText.isEmpty ? "📸 [Image Uploaded]" : userText,
//       });
//       _isLoading = true;
//     });
//     _controller.clear();
//     _scrollToBottom();

//     try {
//       final List<Part> parts = [
//         TextPart(mitraSystemPrompt),
//         TextPart(userText.isEmpty ? "Analyze this image." : userText),
//       ];
//       if (imageBytes != null) {
//         parts.add(DataPart('image/jpeg', imageBytes));
//       }

//       final response = await _model!.generateContent([Content.multi(parts)]);
//       setState(() {
//         messages.add({
//           "role": "bot",
//           "text": response.text ?? "⚠️ No response from KIIT Mitra.",
//         });
//       });
//     } catch (e) {
//       setState(() => messages.add({"role": "bot", "text": "❌ Error: $e"}));
//     } finally {
//       setState(() {
//         _isLoading = false;
//         _selectedImage = null;
//       });
//       _scrollToBottom();
//     }
//   }

//   void _listenVoice() async {
//     if (!_isListening) {
//       bool available = await _speech.initialize();
//       if (available) {
//         setState(() => _isListening = true);
//         _speech.listen(onResult: (res) => setState(() => _controller.text = res.recognizedWords));
//       }
//     } else {
//       setState(() => _isListening = false);
//       _speech.stop();
//     }
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(_scrollController.position.maxScrollExtent,
//             duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [kiitBgGradientStart, kiitBgGradientEnd],
//           ),
//         ),
//         child: Column(
//           children: [
//             _buildAppBar(),
//             Expanded(
//               child: Container(
//                 decoration: const BoxDecoration(
//                   color: kiitWhite,
//                   borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
//                 ),
//                 child: FadeTransition(
//                   opacity: _fadeAnimation,
//                   child: ScaleTransition(scale: _scaleAnimation, child: _buildChatArea()),
//                 ),
//               ),
//             ),
//             _buildInputArea(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAppBar() {
//     return Container(
//       padding: const EdgeInsets.only(top: 50, left: 10, right: 20, bottom: 20),
//       child: Row(
//         children: [
//           IconButton(icon: const Icon(Icons.arrow_back, color: kiitWhite), onPressed: () => Navigator.pop(context)),
//           const CircleAvatar(backgroundColor: kiitWhite, child: Icon(Icons.school, color: kiitDeepPurple)),
//           const SizedBox(width: 15),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("KIIT MITRA", style: TextStyle(color: kiitWhite, fontSize: 18, fontWeight: FontWeight.bold)),
//                 Text("AI PYQ Tutor", style: TextStyle(color: Colors.white70, fontSize: 12)),
//               ],
//             ),
//           ),
//           IconButton(icon: const Icon(Icons.delete_sweep, color: kiitWhite), onPressed: () => setState(() => messages.clear())),
//         ],
//       ),
//     );
//   }

//   Widget _buildChatArea() {
//     return Column(
//       children: [
//         Expanded(
//           child: ListView.builder(
//             controller: _scrollController,
//             padding: const EdgeInsets.all(20),
//             itemCount: messages.length,
//             itemBuilder: (context, index) {
//               final msg = messages[index];
//               return _buildBubble(msg["text"]!, msg["role"] == "user");
//             },
//           ),
//         ),
//         if (_isLoading) _buildTypingIndicator(),
//       ],
//     );
//   }

//   Widget _buildBubble(String text, bool isUser) {
//     return Align(
//       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 8),
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: isUser ? kiitDeepPurple : kiitGray,
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(15),
//             topRight: const Radius.circular(15),
//             bottomLeft: Radius.circular(isUser ? 15 : 0),
//             bottomRight: Radius.circular(isUser ? 0 : 15),
//           ),
//         ),
//         child: MarkdownBody(
//           data: text,
//           styleSheet: MarkdownStyleSheet(p: TextStyle(color: isUser ? kiitWhite : Colors.black87)),
//         ),
//       ),
//     );
//   }

//   Widget _buildTypingIndicator() {
//     return const Padding(
//       padding: EdgeInsets.all(16),
//       child: Row(
//         children: [
//           SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: kiitDeepPurple)),
//           SizedBox(width: 8),
//           Text("Mitra is thinking...", style: TextStyle(fontSize: 12, color: kiitDeepPurple)),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputArea() {
//     return Container(
//       color: kiitWhite,
//       padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//       child: Row(
//         children: [
//           IconButton(icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: kiitDeepPurple), onPressed: _listenVoice),
//           IconButton(
//             icon: const Icon(Icons.camera_alt, color: kiitDeepPurple),
//             onPressed: () async {
//               final f = await _picker.pickImage(source: ImageSource.gallery);
//               if (f != null) {
//                 setState(() => _selectedImage = File(f.path));
//                 _sendMessage(isImage: true);
//               }
//             },
//           ),
//           Expanded(
//             child: TextField(
//               controller: _controller,
//               decoration: InputDecoration(
//                 hintText: "Ask KIIT Mitra...",
//                 filled: true,
//                 fillColor: kiitGray,
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
//               ),
//             ),
//           ),
//           IconButton(icon: const Icon(Icons.send, color: kiitDeepPurple), onPressed: () => _sendMessage()),
//         ],
//       ),
//     );
//   }
// }


// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:image_picker/image_picker.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:flutter_markdown/flutter_markdown.dart';

// const Color kiitDeepPurple = Color(0xFF5E35B1);
// const Color kiitLightPurple = Color(0xFF9575CD);
// const Color kiitBgGradientStart = Color(0xFF4527A0);
// const Color kiitBgGradientEnd = Color(0xFF7E57C2);
// const Color kiitWhite = Colors.white;
// const Color kiitGray = Color(0xFFF5F5F5);

// class AIBotPage extends StatefulWidget {
//   const AIBotPage({super.key});

//   @override
//   State<AIBotPage> createState() => _AIBotPageState();
// }

// class _AIBotPageState extends State<AIBotPage> with TickerProviderStateMixin {
//   final TextEditingController _controller = TextEditingController();
//   final List<Map<String, String>> messages = [];
//   final stt.SpeechToText _speech = stt.SpeechToText();
//   final ImagePicker _picker = ImagePicker();
//   final ScrollController _scrollController = ScrollController();

//   bool _isListening = false;
//   bool _isLoading = false;
//   File? _selectedImage;
//   GenerativeModel? _model;

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _scaleAnimation;

//   static const String mitraWelcome =
//       "Hello KIITian! I'm **KIIT Mitra**. I can solve PYQs, explain concepts, and guide you through the KIIT campus. How can I help today?";
//   static const String mitraSystemPrompt = """
//   You are KIIT Mitra, an academic expert for KIIT University. 
//   Your primary goal is solving Previous Year Questions (PYQs) and explaining the KIIT syllabus.
//   Use Markdown for math formulas and code blocks. Be professional but helpful.
//   """;

//   @override
//   void initState() {
//     super.initState();
//     _initializeModel();
//     _setupAnimations();
//     WidgetsBinding.instance.addPostFrameCallback((_) => _addWelcomeMessage());
//   }

//   void _initializeModel() {
//     final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
//     if (apiKey.isNotEmpty) {
//       _model = GenerativeModel(model: "gemini-2.5-flash", apiKey: apiKey);
//     }
//   }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//     _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
//     );
//     _animationController.forward();
//   }

//   void _addWelcomeMessage() {
//     if (!mounted) return;
//     setState(() => messages.add({"role": "bot", "text": mitraWelcome}));
//   }

//   Future<void> _sendMessage({bool isImage = false}) async {
//     if (!mounted || _model == null) return;
//     if (!isImage && _controller.text.trim().isEmpty) return;

//     final userText = _controller.text.trim();
//     String? base64Image;
//     if (isImage && _selectedImage != null) {
//       base64Image = base64Encode(await _selectedImage!.readAsBytes());
//     }

//     setState(() {
//       messages.add({
//         "role": "user",
//         "text": userText.isEmpty ? "[PYQ Document Uploaded]" : userText,
//       });
//       _isLoading = true;
//     });
//     _controller.clear();
//     _scrollToBottom();

//     try {
//       final prompt = Content.multi([
//         TextPart(mitraSystemPrompt),
//         TextPart(
//           userText.isEmpty ? "Analyze this academic document/image." : userText,
//         ),
//         if (base64Image != null)
//           DataPart("image/jpeg", base64Decode(base64Image)),
//       ]);
//       final response = await _model!.generateContent([prompt]);
//       setState(
//         () => messages.add({
//           "role": "bot",
//           "text": response.text ?? "⚠️ No response from KIIT Mitra.",
//         }),
//       );
//     } catch (e) {
//       setState(() => messages.add({"role": "bot", "text": "❌ Error: $e"}));
//     } finally {
//       setState(() => _isLoading = false);
//       _scrollToBottom();
//       _selectedImage = null;
//     }
//   }

//   void _listenVoice() async {
//     if (!_isListening) {
//       bool available = await _speech.initialize(
//         onStatus: (status) {
//           if (status == "done") setState(() => _isListening = false);
//         },
//         onError: (e) => setState(() => _isListening = false),
//       );
//       if (available) {
//         setState(() => _isListening = true);
//         _speech.listen(
//           onResult: (res) =>
//               setState(() => _controller.text = res.recognizedWords),
//         );
//       }
//     } else {
//       setState(() => _isListening = false);
//       _speech.stop();
//     }
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [kiitBgGradientStart, kiitBgGradientEnd],
//           ),
//         ),
//         child: Column(
//           children: [
//             _buildAppBar(),
//             Expanded(
//               child: FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: ScaleTransition(
//                   scale: _scaleAnimation,
//                   child: _buildChatArea(),
//                 ),
//               ),
//             ),
//             _buildInputArea(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAppBar() {
//     return Container(
//       padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
//       child: Row(
//         children: [
//           IconButton(
//             icon: const Icon(Icons.arrow_back, color: kiitWhite),
//             onPressed: () => Navigator.pop(context),
//           ),
//           const CircleAvatar(
//             backgroundColor: kiitWhite,
//             child: Icon(Icons.school, color: kiitDeepPurple),
//           ),
//           const SizedBox(width: 15),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "KIIT MITRA",
//                   style: TextStyle(
//                     color: kiitWhite,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     letterSpacing: 1.2,
//                   ),
//                 ),
//                 Text(
//                   "AI PYQ Tutor",
//                   style: TextStyle(color: Colors.white70, fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete_sweep, color: kiitWhite),
//             onPressed: () => setState(() => messages.clear()),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildChatArea() {
//     return Container(
//       decoration: const BoxDecoration(
//         color: kiitWhite,
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(20),
//               itemCount: messages.length,
//               itemBuilder: (context, index) {
//                 final msg = messages[index];
//                 bool isUser = msg["role"] == "user";
//                 return _buildBubble(msg["text"]!, isUser);
//               },
//             ),
//           ),
//           if (_isLoading) _buildTypingIndicator(),
//         ],
//       ),
//     );
//   }

//   Widget _buildBubble(String text, bool isUser) {
//     return Align(
//       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 8),
//         padding: const EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: isUser ? kiitDeepPurple : kiitGray,
//           borderRadius: BorderRadius.only(
//             topLeft: const Radius.circular(15),
//             topRight: const Radius.circular(15),
//             bottomLeft: Radius.circular(isUser ? 15 : 0),
//             bottomRight: Radius.circular(isUser ? 0 : 15),
//           ),
//         ),
//         child: MarkdownBody(
//           data: text,
//           styleSheet: MarkdownStyleSheet(
//             p: TextStyle(color: isUser ? kiitWhite : Colors.black87),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTypingIndicator() {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           const SizedBox(
//             width: 12,
//             height: 12,
//             child: CircularProgressIndicator(
//               strokeWidth: 2,
//               color: kiitDeepPurple,
//             ),
//           ),
//           const SizedBox(width: 8),
//           const Text(
//             "Mitra is thinking...",
//             style: TextStyle(
//               fontSize: 12,
//               fontStyle: FontStyle.italic,
//               color: kiitDeepPurple,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputArea() {
//     return Container(
//       color: kiitWhite,
//       padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//       child: Row(
//         children: [
//           IconButton(
//             icon: Icon(
//               _isListening ? Icons.mic : Icons.mic_none,
//               color: kiitDeepPurple,
//             ),
//             onPressed: _listenVoice,
//           ),
//           IconButton(
//             icon: const Icon(Icons.camera_alt, color: kiitDeepPurple),
//             onPressed: () async {
//               final f = await _picker.pickImage(source: ImageSource.gallery);
//               if (f != null) {
//                 setState(() => _selectedImage = File(f.path));
//                 _sendMessage(isImage: true);
//               }
//             },
//           ),
//           Expanded(
//             child: TextField(
//               controller: _controller,
//               decoration: InputDecoration(
//                 hintText: "Ask a question...",
//                 filled: true,
//                 fillColor: kiitGray,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(25),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           CircleAvatar(
//             backgroundColor: kiitDeepPurple,
//             child: IconButton(
//               icon: const Icon(Icons.send, color: kiitWhite),
//               onPressed: () => _sendMessage(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
