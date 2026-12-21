import 'package:equatable/equatable.dart';

class AppFailure extends Equatable {
  const AppFailure({
    required this.message,
    this.code,
    this.isRecoverable = true,
  });

  final String message;
  final String? code;
  final bool isRecoverable;

  @override
  List<Object?> get props => [message, code, isRecoverable];
}
