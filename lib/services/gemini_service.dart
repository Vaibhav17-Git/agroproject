// lib/services/gemini_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter_application_1/models/crop_model.dart';
import 'package:http/http.dart' as http;


class GeminiService {
  // ✅ CORRECT: No spaces, valid API key
  static const String apiKey = "AIzaSyCUNfBWU1e-tMV_mcobkrRcVgL9SKAx4ko";
  
  // ✅ CORRECT: Proper URL without extra spaces
  static const String _baseUrl = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";

  Future<DiagnosisModel?> analyzeCropImage(String imagePath) async {
    try {
      // Read image file and convert to base64
      final imageFile = File(imagePath);
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      // ✅ CORRECT: URL with proper API key parameter
      final url = Uri.parse('$_baseUrl?key=$apiKey');
      
      final requestBody = {
        "contents": [
          {
            "parts": [
              {
                "text": """You are an expert agricultural pathologist. Analyze this crop image and provide a detailed diagnosis in JSON format.

Identify:
1. The type of crop/plant
2. Any diseases or health issues present
3. Severity level (Mild, Moderate, Severe, Critical)
4. Detailed description of the condition
5. List of visible symptoms
6. Confidence level (0-100)
7. Comprehensive treatment plan with weekly schedule for 4 weeks
8. Preventive measures

Respond ONLY with valid JSON in this exact format:
{
  "cropType": "name of the crop",
  "diseaseName": "specific disease name or 'Healthy' if no disease",
  "severity": "Mild/Moderate/Severe/Critical",
  "description": "detailed description of the condition",
  "symptoms": ["symptom1", "symptom2", "symptom3"],
  "confidence": 85,
  "treatment": "brief treatment summary",
  "treatmentPlan": {
    "weeklySchedule": [
      {
        "week": 1,
        "title": "Initial Treatment",
        "actions": ["action1", "action2", "action3"],
        "notes": "important notes for week 1"
      },
      {
        "week": 2,
        "title": "Follow-up Treatment",
        "actions": ["action1", "action2"],
        "notes": "notes for week 2"
      },
      {
        "week": 3,
        "title": "Monitoring Phase",
        "actions": ["action1", "action2"],
        "notes": "notes for week 3"
      },
      {
        "week": 4,
        "title": "Final Assessment",
        "actions": ["action1", "action2"],
        "notes": "notes for week 4"
      }
    ],
    "generalAdvice": "general advice for managing the condition",
    "preventiveMeasures": ["measure1", "measure2", "measure3"]
  }
}

If the image is not a crop/plant, respond with an error in the description field."""
              },
              {
                "inline_data": {
                  "mime_type": "image/jpeg",
                  "data": base64Image
                }
              }
            ]
          }
        ],
        "generationConfig": {
          "temperature": 0.4,
          "topK": 32,
          "topP": 1,
          "maxOutputTokens": 2048,
        }
      };

      print('🔄 Sending request to Gemini API...');
      
      // Make API request
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      print('📡 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Extract the text response from Gemini
        final textResponse = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        
        if (textResponse != null) {
          print('✅ Received response from Gemini');
          
          // Parse the JSON response from Gemini
          final cleanedResponse = _extractJsonFromResponse(textResponse);
          print('🧹 Cleaned response: $cleanedResponse');
          
          final diagnosisData = jsonDecode(cleanedResponse);
          
          // Create diagnosis model
          return DiagnosisModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            imagePath: imagePath,
            cropType: diagnosisData['cropType'],
            diseaseName: diagnosisData['diseaseName'],
            severity: diagnosisData['severity'],
            description: diagnosisData['description'],
            symptoms: diagnosisData['symptoms'] != null 
                ? List<String>.from(diagnosisData['symptoms'])
                : null,
            confidence: diagnosisData['confidence']?.toDouble(),
            treatment: diagnosisData['treatment'],
            treatmentPlan: diagnosisData['treatmentPlan'] != null
                ? TreatmentPlan.fromJson(diagnosisData['treatmentPlan'])
                : null,
            diagnosedAt: DateTime.now(),
          );
        } else {
          print('❌ No text response in Gemini API response');
          throw Exception('No analysis result from Gemini API');
        }
      } else {
        print('❌ Gemini API Error: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to analyze image: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 Error analyzing crop image: $e');
      throw Exception('Failed to analyze image: $e');
    }
  }

  // Helper method to extract JSON from markdown code blocks or plain text
  String _extractJsonFromResponse(String response) {
    // Remove markdown code blocks if present
    String cleaned = response.trim();
    
    // Remove ```json and ``` markers
    cleaned = cleaned.replaceAll(RegExp(r'^```json\s*'), '');
    cleaned = cleaned.replaceAll(RegExp(r'^```\s*'), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s*```$'), '');
    
    return cleaned.trim();
  }
}