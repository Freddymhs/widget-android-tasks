import '../../1_domain/entities/case_entity.dart';

Map<String, dynamic> caseToJson(CaseEntity item) => {
      'name': item.name,
      'nextStep': item.nextStep,
      'nextStepDate': item.nextStepDate?.toIso8601String(),
    };

CaseEntity caseFromJson(Map<String, dynamic> json) {
  final date = json['nextStepDate'] as String?;
  return CaseEntity(
    name: json['name'] as String,
    nextStep: json['nextStep'] as String?,
    nextStepDate: date == null ? null : DateTime.parse(date),
  );
}
