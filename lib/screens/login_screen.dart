import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/brand.dart';
import 'catalog_screen.dart';
import '../widgets/editorial_image.dart';

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final auth = AuthService();
  final user = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  Map<String, dynamic>? profile;
  bool busy = true;
  bool obscure = true;
  String error = '';
  @override
  void initState() {
    super.initState();
    restore();
  }

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> restore() async {
    try {
      final p = await auth.fetchCurrentUser();
      if (mounted) setState(() => profile = p);
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo verificar la sesión');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> login() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = '';
    });
    try {
      if (await auth.login(user.text.trim(), password.text)) {
        await restore();
      } else if (mounted) {
        setState(() => error = 'Credenciales incorrectas');
      }
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo conectar');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (busy) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (profile != null) {
      return CatalogScreen(
        profile: profile!,
        onLogout: () async {
          await auth.logout();
          if (mounted) {
            setState(() {
              profile = null;
              password.clear();
            });
          }
        },
      );
    }
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 300,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const EditorialImage(editorial: true),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black38,
                            Colors.transparent,
                            Colors.black54,
                          ],
                        ),
                      ),
                    ),
                    const Positioned(
                      top: 20,
                      left: 24,
                      child: Brand(color: Colors.white),
                    ),
                    const Positioned(
                      bottom: 24,
                      left: 24,
                      right: 24,
                      child: Text(
                        'Una selección excepcional,\ntodos los días.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BIENVENIDA DE NUEVO',
                        style: TextStyle(
                          color: t.colorScheme.primary,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tu mundo,\nbien elegido.',
                        style: t.textTheme.headlineMedium?.copyWith(
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Accede a tu cuenta para continuar.',
                        style: t.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Usuario',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: user,
                        decoration: const InputDecoration(
                          hintText: 'Introduce tu usuario',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Campo requerido'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Contraseña',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: password,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          hintText: 'Introduce tu contraseña',
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(
                              obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Campo requerido' : null,
                      ),
                      if (error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            error,
                            style: TextStyle(color: t.colorScheme.error),
                          ),
                        ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: login,
                          child: const Text('Iniciar sesión'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
