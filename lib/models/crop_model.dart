// lib/models/diagnosis_model.dart

class DiagnosisModel {
  final String id;
  final String imagePath;
  final String? diseaseName;
  final String? cropType;
  final String? severity;
  final String? description;
  final String? treatment;
  final List<String>? symptoms;
  final TreatmentPlan? treatmentPlan;
  final DateTime diagnosedAt;
  final double? confidence;

  DiagnosisModel({
    required this.id,
    required this.imagePath,
    this.diseaseName,
    this.cropType,
    this.severity,
    this.description,
    this.treatment,
    this.symptoms,
    this.treatmentPlan,
    required this.diagnosedAt,
    this.confidence,
  });

  factory DiagnosisModel.fromJson(Map<String, dynamic> json) {
    return DiagnosisModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      imagePath: json['imagePath'] ?? '',
      diseaseName: json['diseaseName'],
      cropType: json['cropType'],
      severity: json['severity'],
      description: json['description'],
      treatment: json['treatment'],
      symptoms: json['symptoms'] != null 
          ? List<String>.from(json['symptoms']) 
          : null,
      treatmentPlan: json['treatmentPlan'] != null
          ? TreatmentPlan.fromJson(json['treatmentPlan'])
          : null,
      diagnosedAt: json['diagnosedAt'] != null
          ? DateTime.parse(json['diagnosedAt'])
          : DateTime.now(),
      confidence: json['confidence']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'diseaseName': diseaseName,
      'cropType': cropType,
      'severity': severity,
      'description': description,
      'treatment': treatment,
      'symptoms': symptoms,
      'treatmentPlan': treatmentPlan?.toJson(),
      'diagnosedAt': diagnosedAt.toIso8601String(),
      'confidence': confidence,
    };
  }
}

class TreatmentPlan {
  final List<WeeklyTreatment> weeklySchedule;
  final String? generalAdvice;
  final List<String>? preventiveMeasures;

  TreatmentPlan({
    required this.weeklySchedule,
    this.generalAdvice,
    this.preventiveMeasures,
  });

  factory TreatmentPlan.fromJson(Map<String, dynamic> json) {
    return TreatmentPlan(
      weeklySchedule: json['weeklySchedule'] != null
          ? (json['weeklySchedule'] as List)
              .map((e) => WeeklyTreatment.fromJson(e))
              .toList()
          : [],
      generalAdvice: json['generalAdvice'],
      preventiveMeasures: json['preventiveMeasures'] != null
          ? List<String>.from(json['preventiveMeasures'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weeklySchedule': weeklySchedule.map((e) => e.toJson()).toList(),
      'generalAdvice': generalAdvice,
      'preventiveMeasures': preventiveMeasures,
    };
  }
}

class WeeklyTreatment {
  final int week;
  final String title;
  final List<String> actions;
  final String? notes;

  WeeklyTreatment({
    required this.week,
    required this.title,
    required this.actions,
    this.notes,
  });

  factory WeeklyTreatment.fromJson(Map<String, dynamic> json) {
    return WeeklyTreatment(
      week: json['week'] ?? 1,
      title: json['title'] ?? '',
      actions: json['actions'] != null
          ? List<String>.from(json['actions'])
          : [],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'week': week,
      'title': title,
      'actions': actions,
      'notes': notes,
    };
  }
}