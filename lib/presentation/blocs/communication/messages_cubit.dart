import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/repositories.dart';

class ListeCubit extends Cubit<List<String>> {
  final ListeRepository repo;
  final String collection;
  late final StreamSubscription _sub;

  ListeCubit(this.repo, this.collection) : super(const []) {
    _sub = repo
        .textes(collection)
        .listen(emit, onError: (e) => emit(['Erreur : $e']));
  }

  Future<void> ajouter(String texte) => repo.ajouter(collection, texte);

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
