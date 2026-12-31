import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/app_user.dart';
import '../../../domain/repositories/messagerie_repository.dart';

typedef MessagerieState = ({
  List<Map<String, dynamic>> messages,
  String? erreur,
});

class MessagerieCubit extends Cubit<MessagerieState> {
  final MessagerieRepository repo;
  final AppUser user;
  late final StreamSubscription _sub;

  MessagerieCubit(this.repo, this.user) : super((messages: [], erreur: null)) {
    _sub = repo
        .messages(user.uid)
        .listen(
          (m) => emit((messages: m, erreur: null)),
          onError: (e) => emit((messages: [], erreur: '$e')),
        );
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
