import '../data/repositories/repositories_impl.dart';
import '../domain/entities/app_user.dart';
import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/notes/notes_cubit.dart';

AuthBloc creerAuthBloc() => AuthBloc(AuthRepositoryImpl())..add(AppStarted());

NotesCubit creerNotesCubit(AppUser user) =>
    NotesCubit(NotesRepositoryImpl(), user);
