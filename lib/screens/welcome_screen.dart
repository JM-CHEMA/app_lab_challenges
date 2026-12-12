import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'splash_screen.dart';
import 'onboarding_screen.dart';

/// Shows the brand and first-run introduction.
class WelcomeScreen extends StatefulWidget {
  final Widget destination;
  const WelcomeScreen({super.key, required this.destination});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool loading = true;
  bool seen = false;
  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    try {
      seen =
          (await SharedPreferences.getInstance()).getBool('onboarding_seen') ??
          false;
    } catch (_) {
      seen = false;
    }
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => loading = false);
  }

  Future<void> finish() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(
        'onboarding_seen',
        true,
      );
    } catch (_) {}
    if (mounted) setState(() => seen = true);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const SplashScreen();
    if (seen) return widget.destination;
    return OnboardingScreen(onFinish: finish);
  }
}
