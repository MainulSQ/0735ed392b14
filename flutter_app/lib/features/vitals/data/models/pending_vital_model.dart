import 'vital_model.dart';

class PendingVitalModel {
  final VitalModel vital;
  final String createdAt;

  PendingVitalModel({
    required this.vital,
    required this.createdAt,
  });

  factory PendingVitalModel.fromJson(Map<String, dynamic> json) {
    final vital = VitalModel.fromJson(json);
    final String createdAt =
        json['created_at'] as String? ?? DateTime.now().toUtc().toIso8601String();
    return PendingVitalModel(vital: vital, createdAt: createdAt);
  }

  Map<String, dynamic> toJson() {
    final data = vital.toJson();
    data['created_at'] = createdAt;
    return data;
  }
}
