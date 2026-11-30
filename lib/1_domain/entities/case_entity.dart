import 'package:equatable/equatable.dart';

class CaseEntity extends Equatable {
  final String name;
  final String? nextStep;
  final DateTime? nextStepDate;

  const CaseEntity({required this.name, this.nextStep, this.nextStepDate});

  @override
  List<Object?> get props => [name, nextStep, nextStepDate];
}
