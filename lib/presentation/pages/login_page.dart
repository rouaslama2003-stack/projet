import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_constants.dart';
import '../blocs/auth/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  String? _selectedProfile;
  bool _obscurePassword = true;
  bool _isLoading = false;

  static const Color navy = Color(0xFF1D2B60);
  static const Color orange = Color(0xFFFF8A32);
  static const Color cardColor = Color(0xFFF3F6FC);
  static const Color background = Color(0xFFF5F5F5);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final bloc = context.read<AuthBloc>();
    bloc.add(LoginRequested(
      _emailController.text.trim(),
      _passwordController.text,
      AppConstants.roles[_selectedProfile]!,
    ));
    final s = await bloc.stream
        .firstWhere((s) => s.user != null || s.erreur != null);

    if (!mounted) return;
    setState(() => _isLoading = false);
    if (s.erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.erreur!)));
    }
  }

  Future<void> _motDePasseOublie() async {
    final email = _emailController.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (email.isEmpty) {
      messenger.showSnackBar(const SnackBar(
        content: Text("Saisissez d'abord votre email."),
      ));
      return;
    }
    String message;
    try {
      await context.read<AuthBloc>().reinitialiserMotDePasse(email);
      message = 'Si un compte existe pour $email, '
          'un lien de réinitialisation vient de lui être envoyé.';
    } catch (e) {
      message = '$e';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 252,
              constraints: const BoxConstraints(minHeight: 546),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: cardColor,
                border: Border.all(color: const Color(0xFFF0E5DC), width: 1),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 160),

                    // LOGO
                    const Text('🎓', style: TextStyle(fontSize: 35)),

                    const SizedBox(height: 2),

                    const Text(
                      'EduLycée',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 29),

                    // PROFIL
                    DropdownButtonFormField<String>(
                      initialValue: _selectedProfile,
                      decoration: _inputDecoration('Profil'),
                      icon: const Icon(Icons.arrow_drop_down, size: 18),
                      items: const [
                        DropdownMenuItem(value: 'Élève', child: Text('Élève')),
                        DropdownMenuItem(
                          value: 'Parent',
                          child: Text('Parent'),
                        ),
                        DropdownMenuItem(
                          value: 'Professeur',
                          child: Text('Professeur'),
                        ),
                        DropdownMenuItem(
                          value: 'Vie scolaire',
                          child: Text('Vie scolaire'),
                        ),
                        DropdownMenuItem(
                          value: 'Administration',
                          child: Text('Administration'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedProfile = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Choisissez votre profil';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 19),

                    // EMAIL
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('Email'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email obligatoire';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 19),

                    // MOT DE PASSE
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: _inputDecoration(
                        'Mot de passe',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 17,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Mot de passe obligatoire';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // MOT DE PASSE OUBLIE
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _motDePasseOublie,
                        child: const Text(
                          'MOT DE PASSE OUBLIE ?',
                          style: TextStyle(
                            fontSize: 9,
                            color: orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // BOUTON CONNEXION
                    SizedBox(
                      width: double.infinity,
                      height: 33,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 17,
                                width: 17,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'SE CONNECTER',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 10),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: orange, width: 1),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: Colors.red, width: 1),
      ),
    );
  }
}
