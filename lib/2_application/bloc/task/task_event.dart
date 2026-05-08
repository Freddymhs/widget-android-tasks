import 'package:equatable/equatable.dart';

//! DELETE — ampliar en FASE_3 si se agregan filtros

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TaskEvent {
  const LoadTasksEvent();
}
