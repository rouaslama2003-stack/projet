import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/entities/note.dart';
import '../../../domain/repositories/repositories.dart';

typedef NotesState = ({List<Note> notes, String? erreur});

class NotesCubit extends Cubit<NotesState> {
  final NotesRepository repo;
  final AppUser user;
  late final StreamSubscription _sub;
  NotesCubit(this.repo, this.user) : super((notes: [], erreur: null)) {
    _sub = repo.notes(user).listen(
        (n) => emit((notes: n, erreur: null)),
        onError: (e) => emit((notes: <Note>[], erreur: '$e')));
  }
  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
