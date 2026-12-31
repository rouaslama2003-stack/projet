import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/utilisateurs_repository.dart';

class UtilisateursCubit extends Cubit<List<Map<String, dynamic>>> {
  final UtilisateursRepository repo;
  late final StreamSubscription _sub;

  UtilisateursCubit(this.repo) : super(const []) {
    _sub = repo.liste().listen(emit, onError: addError);
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
