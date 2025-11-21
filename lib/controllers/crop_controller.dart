// lib/controllers/crop_controller.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/crop_model.dart';

import '../services/gemini_service.dart';

class CropController extends ChangeNotifier {
  final GeminiService _geminiService = GeminiService();
  
  DiagnosisModel? _currentDiagnosis;
  List<DiagnosisModel> _diagnosisHistory = [];
  bool _isProcessing = false;
  String? _errorMessage;

  DiagnosisModel? get currentDiagnosis => _currentDiagnosis;
  List<DiagnosisModel> get diagnosisHistory => _diagnosisHistory;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  // Diagnose crop using Gemini AI
  Future<bool> diagnoseCrop(String imagePath) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final diagnosis = await _geminiService.analyzeCropImage(imagePath);
      
      if (diagnosis != null) {
        _currentDiagnosis = diagnosis;
        
        // Add to history (keep last 10 diagnoses)
        _diagnosisHistory.insert(0, diagnosis);
        if (_diagnosisHistory.length > 10) {
          _diagnosisHistory = _diagnosisHistory.sublist(0, 10);
        }
        
        _isProcessing = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to analyze the image. Please try again.';
        _isProcessing = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }

  // Clear current diagnosis
  void clearCurrentDiagnosis() {
    _currentDiagnosis = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all history
  void clearHistory() {
    _diagnosisHistory.clear();
    notifyListeners();
  }

  // Get diagnosis by ID
  DiagnosisModel? getDiagnosisById(String id) {
    try {
      return _diagnosisHistory.firstWhere((d) => d.id == id);
    } catch (e) {
      return null;
    }
  }

  // Remove diagnosis from history
  void removeDiagnosis(String id) {
    _diagnosisHistory.removeWhere((d) => d.id == id);
    notifyListeners();
  }
}