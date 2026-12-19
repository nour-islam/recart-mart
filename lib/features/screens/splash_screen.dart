import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'home_screen.dart';
import 'auth_screens.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  late final AnimationController _cartController;
  late final Animation<Offset> _cartAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _cartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _cartAnimation = Tween<Offset>(
      begin: const Offset(-3.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cartController, curve: Curves.easeOutBack),
    );

    _cartController.forward();

    _timer = Timer(const Duration(seconds: 4), _goNext);
  }

  bool _navigated = false;

  Future<void> _goNext() async {
    _timer?.cancel();
    if (!mounted || _navigated) return;
    _navigated = true;
    // Log in once: restore the saved session (Firebase Auth or local
    // fallback) and go straight in. Only a signed-out user, or a
    // session that fails to restore, sees the Customer/Seller choice again.
    try {
      await AuthService.load().timeout(const Duration(seconds: 5));
    } catch (_) {}
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) =>
                // Everyone lands on the normal Home; sellers reach
                // their Dashboard from its bottom tab when they want
                // to sell or manage the store.
                !AuthService.isSignedIn
                    ? const WelcomeChoiceScreen()
                    : const HomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: GestureDetector(
        onTap: _goNext,
        child: Stack(
          children: [
            Positioned(
              top: -90,
              left: -90,
              child: Container(
                width: 220,
                height: 220,
                decoration: const BoxDecoration(
                  color: energyOrange,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -110,
              right: -90,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  color: ecoGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SlideTransition(
                          position: _cartAnimation,
                          child: Image.asset(
                            'lib/assets/images/logo.png',
                            width: 160,
                            height: 160,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                            ),
                            children: [
                              TextSpan(
                                text: 'Recart ',
                                style: TextStyle(color: deepNavy),
                              ),
                              TextSpan(
                                text: 'mart',
                                style: TextStyle(color: energyOrange),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Buy  •  Sell  •  Recycle',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.5,
                            color: deepNavy,
                          ),
                        ),
                        const SizedBox(height: 34),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(
                              child: _SplashFeature(
                                icon: Icons.shopping_bag_outlined,
                                label: 'New\nProducts',
                                color: deepNavy,
                              ),
                            ),
                            _buildDivider(),
                            const Expanded(
                              child: _SplashFeature(
                                icon: Icons.autorenew,
                                label: 'Used\nProducts',
                                color: energyOrange,
                              ),
                            ),
                            _buildDivider(),
                            const Expanded(
                              child: _SplashFeature(
                                icon: Icons.recycling,
                                label: 'Refurbished &\nRecycled Goods',
                                color: ecoGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 38),
                        const Text(
                          'More than a store..',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            color: deepNavy,
                          ),
                        ),
                        const Text(
                          'A smarter choice',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                            color: energyOrange,
                          ),
                        ),
                        const SizedBox(height: 34),
                        const SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            color: energyOrange,
                            strokeWidth: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 72,
      margin: const EdgeInsets.only(top: 6),
      color: deepNavy.withValues(alpha: 0.15),
    );
  }
}

class _SplashFeature extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SplashFeature({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: Color(0xFF0B1F44),
            ),
          ),
        ),
      ],
    );
  }
}
