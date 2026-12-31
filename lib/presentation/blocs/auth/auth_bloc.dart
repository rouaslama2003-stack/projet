import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/app_user.dart';
import '../../../domain/repositories/repositories.dart';

sealed class AuthEvent {}

class AppStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email, motDePasse, role;
  LoginRequested(this.email, this.motDePasse, this.role);
}

class LoggedOut extends AuthEvent {}

typedef AuthState = ({AppUser? user, String? erreur});

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  /// Envoie l'email de réinitialisation ; lance une Failure en cas d'échec.
  Future<void> reinitialiserMotDePasse(String email) =>
      _repo.reinitialiserMotDePasse(email);

  AuthBloc(AuthRepository repo)
      : _repo = repo,
        super((user: null, erreur: null)) {
    on<AuthEvent>((event, emit) async {
      if (event is LoginRequested) emit((user: null, erreur: null));
      try {
        final user = switch (event) {
          AppStarted() => await repo.utilisateurActuel(),
          LoginRequested e =>
            await repo.connecter(e.email, e.motDePasse, e.role),
          LoggedOut() => await repo.deconnecter().then((_) => null),
        };
        emit((user: user, erreur: null));
      } catch (e) {
        emit((user: null, erreur: '$e'));
      }
    });
  }
}
