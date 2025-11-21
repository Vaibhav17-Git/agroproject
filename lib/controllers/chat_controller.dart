import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import '../models/chat_model.dart';

class ChatController extends GetxController {
  // Chat state
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isTyping = false.obs;
  final RxnString errorMessage = RxnString(null);

  // Speech & TTS
  RxBool isListening = false.obs;
  RxBool isSpeaking = false.obs;
  RxString recognizedText = ''.obs;
  late stt.SpeechToText _speechToText;
  late FlutterTts _flutterTts;

  // Gemini API (replace with your key)
  final String apiKey = 'AIzaSyCze_JRJ29cNS5u7iROmtEYZhfuonwUnoc';
  String get apiUrl => 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey';

  // Conversation history
  final List<Map<String, String>> conversationHistory = [];

  @override
  void onInit() {
    super.onInit();
    _initSpeech();
    _initTts();
    _addBotMessage(
      'Hello! I am your agricultural assistant. I can help you with:\n'
      '• Crop management and cultivation\n'
      '• Pest and disease control\n'
      '• Fertilizer recommendations\n'
      '• Irrigation and water management\n'
      '• Soil health\n'
      '• Weather-related advice\n\n'
      'How can I assist you today? You can type or use voice input!'
    );
  }

  // Initialize speech recognition
  Future<void> _initSpeech() async {
    _speechToText = stt.SpeechToText();
    var micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      Get.snackbar('Permission', 'Microphone permission is required');
      return;
    }
    _speechToText.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') isListening.value = false;
      },
      onError: (error) {
        isListening.value = false;
        Get.snackbar('Error', 'Speech recognition error: ${error.errorMsg}');
      },
    );
  }

  // Initialize TTS
  Future<void> _initTts() async {
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage("en-IN");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    _flutterTts.setStartHandler(() => isSpeaking.value = true);
    _flutterTts.setCompletionHandler(() => isSpeaking.value = false);
    _flutterTts.setErrorHandler((msg) => isSpeaking.value = false);
  }

  Future<void> startListening() async {
    if (!_speechToText.isAvailable || isListening.value) return;
    recognizedText.value = '';
    isListening.value = true;
    await _speechToText.listen(
      onResult: (result) => recognizedText.value = result.recognizedWords,
      listenFor: const Duration(seconds: 30),
      partialResults: true,
      localeId: 'en_IN',
      cancelOnError: true,
    );
  }

  Future<void> stopListening() async {
    if (!isListening.value) return;
    await _speechToText.stop();
    isListening.value = false;

    if (recognizedText.value.isNotEmpty) {
      sendMessage(recognizedText.value, isAudioInput: true);
      recognizedText.value = '';
    }
  }

  Future<void> speak(String text) async {
    if (isSpeaking.value) await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
    isSpeaking.value = false;
  }

  // Send message to AI
  Future<void> sendMessage(String message, {bool isAudioInput = false}) async {
    if (message.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: message,
      isUser: true,
      timestamp: DateTime.now(),
      isAudio: isAudioInput,
    );
    messages.add(userMessage);

    conversationHistory.add({'role': 'user', 'content': message});
    isTyping.value = true;
    errorMessage.value = null;

    try {
      final response = await _callGeminiAPI(message);
      if (response != null && response.isNotEmpty) {
        _addBotMessage(response);
        conversationHistory.add({'role': 'assistant', 'content': response});
        if (isAudioInput) await speak(response);
      } else {
        throw Exception('Empty response');
      }
    } catch (e) {
      errorMessage.value = 'Failed to get response';
      _addBotMessage('Sorry, something went wrong.');
    } finally {
      isTyping.value = false;
    }
  }

  Future<String?> _callGeminiAPI(String userMessage) async {
    final prompt = _buildPrompt(userMessage);
    final requestBody = {
      'contents': [
        {'parts': [{'text': prompt}]}
      ],
      'generationConfig': {'temperature': 0.7, 'topK': 40, 'topP': 0.95, 'maxOutputTokens': 1024},
      'safetySettings': [
        {'category': 'HARM_CATEGORY_HARASSMENT','threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
        {'category': 'HARM_CATEGORY_HATE_SPEECH','threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
        {'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT','threshold': 'BLOCK_MEDIUM_AND_ABOVE'},
        {'category': 'HARM_CATEGORY_DANGEROUS_CONTENT','threshold': 'BLOCK_MEDIUM_AND_ABOVE'}
      ]
    };

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(requestBody),
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['candidates'] != null && data['candidates'].isNotEmpty) {
        final candidate = data['candidates'][0];
        if (candidate['content'] != null && candidate['content']['parts'] != null) {
          return candidate['content']['parts'][0]['text'];
        }
      }
    }
    return null;
  }

  String _buildPrompt(String userMessage) {
    String systemContext = '''You are an expert agricultural assistant for Indian farmers. 
Provide practical, actionable advice on farming, crops, pests, diseases, irrigation, fertilizers, and soil management.
Keep responses clear, concise, and helpful. Use simple language that farmers can understand.
Focus on Indian agricultural practices and crops common in India.

''';
    if (conversationHistory.length > 1) {
      systemContext += 'Previous conversation:\n';
      int startIndex = conversationHistory.length > 6 ? conversationHistory.length - 6 : 0;
      for (int i = startIndex; i < conversationHistory.length; i++) {
        final msg = conversationHistory[i];
        systemContext += '${msg['role'] == 'user' ? 'User' : 'Assistant'}: ${msg['content']}\n';
      }
      systemContext += '\n';
    }
    return '${systemContext}User: $userMessage\nAssistant:';
  }

  void _addBotMessage(String message) {
    messages.add(ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: message,
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  void clearChat() {
    messages.clear();
    conversationHistory.clear();
    errorMessage.value = null;
    stopSpeaking();
    _addBotMessage('Chat cleared. How can I help you with your farming questions?');
  }

  void clearError() => errorMessage.value = null;

  @override
  void onClose() {
    conversationHistory.clear();
    _speechToText.stop();
    _flutterTts.stop();
    super.onClose();
  }
}
