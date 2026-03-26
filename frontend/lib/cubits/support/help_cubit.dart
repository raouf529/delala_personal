import 'package:flutter_bloc/flutter_bloc.dart';

abstract class HelpState {}

class HelpInitial extends HelpState {}

class HelpSending extends HelpState {}

class HelpSent extends HelpState {}

class HelpError extends HelpState {
  final String message;
  HelpError(this.message);
}

class HelpCubit extends Cubit<HelpState> {
  HelpCubit() : super(HelpInitial());

  Future<void> sendProblem(String message) async {
    if (message.trim().isEmpty) {
      emit(HelpError("Message cannot be empty"));
      return;
    }

    emit(HelpSending());

    await Future.delayed(const Duration(seconds: 2)); // simulate API call

    emit(HelpSent());
  }
}
