import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/accessibilite.dart';
import 'firebase_options.dart';
import 'injection/dependency_injection.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Mode hors-ligne : les données déjà lues restent disponibles.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  } catch (e) {
    runApp(ErreurDemarrage(message: e.toString()));
    return;
  }
  runApp(const EduLyceeApp());
}

class ErreurDemarrage extends StatelessWidget {
  final String message;
  const ErreurDemarrage({super.key, required this.message});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Impossible de démarrer EduLycée :\n$message',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
}

class EduLyceeApp extends StatelessWidget {
  const EduLyceeApp({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => creerAuthBloc(),
    child: ValueListenableBuilder(
      valueListenable: modeDaltonien,
      builder: (_, daltonien, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EduLycée',
        theme: themeActuel(daltonien),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state.user;
            if (user == null) return const LoginPage();
            return BlocProvider(
              key: ValueKey(user.uid),
              create: (_) => creerNotesCubit(user),
              child: HomePage(user: user),
            );
          },
        ),
      ),
    ),
  );
}
