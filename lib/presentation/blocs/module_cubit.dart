import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/module.dart';
import '../../domain/repositories/module_repository.dart';

typedef ModuleState = ({
  List<Map<String, dynamic>> items,
  Map<String, String> eleves,
  String? erreur,
});

class ModuleCubit extends Cubit<ModuleState> {
  final ModuleRepository repo;
  final Module module;
  StreamSubscription? _sub;

  ModuleCubit(this.repo, this.module, AppUser user)
    : super((items: [], eleves: {}, erreur: null)) {
    _charger(user);
  }

  Future<void> _charger(AppUser user) async {
    try {
      var eleves = <String, String>{};
      if (module.filtre == 'eleveId' &&
          ['vie_scolaire', 'admin', 'professeur'].contains(user.role)) {
        eleves = await repo.eleves();
      }
      if (isClosed) return;
      _sub = repo
          .lire(module.collection, module.filtre, user)
          .listen(
            (items) => emit((items: items, eleves: eleves, erreur: null)),
            onError: (e) => emit((items: [], eleves: eleves, erreur: '$e')),
          );
    } catch (e) {
      if (!isClosed) emit((items: [], eleves: {}, erreur: '$e'));
    }
  }

  Future<void> ajouter(Map<String, dynamic> donnees) =>
      repo.ajouter(module.collection, donnees);

  Future<void> supprimer(String id) => repo.supprimer(module.collection, id);

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
