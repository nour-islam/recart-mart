import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'home_screen.dart';

/// Entry + login + register screens, split by account type.
///
/// Nour asked for genuinely different pages, not one page with a
/// Customer/Seller toggle:
///
/// * [WelcomeChoiceScreen] — shown after Splash when signed out (and
///   after Logout): two big cards, "I'm a Customer" / "I'm a Seller".
/// * [CustomerLoginScreen] / [CustomerRegisterScreen] — light, warm,
///   orange shopping theme for buyers.
/// * [SellerLoginScreen] / [SellerRegisterScreen] — dark deep-navy +
///   eco-green "Seller Center" theme for store owners.
///
/// The form logic underneath is shared, but each page has its own
/// layout, colours, headline and benefits, and the role is fixed by
/// the page you are on: logging in on the wrong page is rejected by
/// [AuthService.login] with a message pointing to the correct page.
const Color _deepNavy = Color(0xFF0B1F44);
const Color _energyOrange = Color(0xFFF57C00);
const Color _ecoGreen = Color(0xFF22C55E);

bool _isValidEmail(String email) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

void _goHome(BuildContext context) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder:
          // Both roles land on the normal Home; the seller Dashboard
          // is one tap away on its bottom tab.
          (_) => const HomeScreen(),
    ),
    (route) => false,
  );
}

void _showForgotPassword(BuildContext context, String email, Color accent) {
  final clean = email.trim();
  final hasEmail = clean.isNotEmpty && clean.contains('@');
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Reset your password'),
        content: Text(
          hasEmail
              ? 'We will send a password reset link to $clean. '
                  'Check your inbox and follow the instructions.'
              : 'Enter your email address in the form first, then tap '
                  'Forgot Password again and we will send you a reset link.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          if (hasEmail)
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final message = await AuthService.sendPasswordReset(clean);
                if (context.mounted) _showMessage(context, message);
              },
              child: Text('Send Reset Link', style: TextStyle(color: accent)),
            ),
        ],
      );
    },
  );
}

InputDecoration _fieldDecoration({
  required String label,
  required String hint,
  required IconData icon,
  required Color accent,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: _deepNavy),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: const Color(0xFFF8F9FC),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: accent, width: 1.5),
    ),
  );
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.accent,
    required this.obscure,
    required this.onToggle,
    this.onSubmitted,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final Color accent;
  final bool obscure;
  final VoidCallback onToggle;
  final VoidCallback? onSubmitted;
  final List<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      autofillHints: autofillHints,
      textInputAction:
          onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: _fieldDecoration(
        label: label,
        hint: hint,
        icon: Icons.lock_outline,
        accent: accent,
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.color,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child:
            isLoading
                ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }
}

Widget _brandName({Color first = _deepNavy, double fontSize = 34}) {
  return RichText(
    text: TextSpan(
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      children: [
        TextSpan(text: 'Recart ', style: TextStyle(color: first)),
        const TextSpan(text: 'mart', style: TextStyle(color: _energyOrange)),
      ],
    ),
  );
}

/// First screen after Splash when signed out: pick who you are.
class WelcomeChoiceScreen extends StatelessWidget {
  const WelcomeChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: Stack(
        children: [
          Positioned(
            top: -90,
            left: -90,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                color: _energyOrange,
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
                color: _ecoGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Image.asset(
                        'lib/assets/images/logo.png',
                        width: 110,
                        height: 110,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      _brandName(),
                      const SizedBox(height: 6),
                      const Text(
                        'Buy  •  Sell  •  Recycle',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                          color: _deepNavy,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        'Welcome! How will you use Recart mart?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: _deepNavy,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ChoiceCard(
                        key: const ValueKey('choice-customer'),
                        icon: Icons.shopping_bag,
                        iconColor: _energyOrange,
                        background: Colors.white,
                        titleColor: _deepNavy,
                        subtitleColor: Colors.black54,
                        title: "I'm a Customer",
                        arabic: 'أنا مشتري',
                        subtitle:
                            'Shop new, used, refurbished & recycled deals',
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CustomerLoginScreen(),
                              ),
                            ),
                      ),
                      const SizedBox(height: 16),
                      _ChoiceCard(
                        key: const ValueKey('choice-seller'),
                        icon: Icons.storefront,
                        iconColor: _ecoGreen,
                        background: _deepNavy,
                        titleColor: Colors.white,
                        subtitleColor: Colors.white70,
                        title: "I'm a Seller",
                        arabic: 'أنا بائع',
                        subtitle: 'Open your store and sell to buyers',
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SellerLoginScreen(),
                              ),
                            ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'More than a store.. A smarter choice',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _deepNavy,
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
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.titleColor,
    required this.subtitleColor,
    required this.title,
    required this.arabic,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color background;
  final Color titleColor;
  final Color subtitleColor;
  final String title;
  final String arabic;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 34, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title  •  $arabic',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: subtitleColor)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: iconColor),
          ],
        ),
      ),
    );
  }
}

/// Light warm shopping-themed shell shared by the two customer pages.
class _CustomerShell extends StatelessWidget {
  const _CustomerShell({
    required this.headline,
    required this.subtitle,
    required this.child,
  });

  final String headline;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F1),
      body: Stack(
        children: [
          Positioned(
            top: -90,
            left: -90,
            child: Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                color: _energyOrange,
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
                color: _ecoGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(Icons.arrow_back, color: _deepNavy),
                        ),
                      ),
                      Image.asset(
                        'lib/assets/images/logo.png',
                        width: 96,
                        height: 96,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 6),
                      _brandName(fontSize: 30),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _energyOrange.withValues(
                                      alpha: 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.shopping_bag,
                                        size: 15,
                                        color: _energyOrange,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'CUSTOMER',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                          color: _energyOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              headline,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: _deepNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              subtitle,
                              style: const TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 14),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _BenefitChip(
                                  icon: Icons.shopping_bag_outlined,
                                  label: 'New deals',
                                  color: _deepNavy,
                                ),
                                _BenefitChip(
                                  icon: Icons.autorenew,
                                  label: 'Used bargains',
                                  color: _energyOrange,
                                ),
                                _BenefitChip(
                                  icon: Icons.recycling,
                                  label: 'Refurbished',
                                  color: _ecoGreen,
                                ),
                                _BenefitChip(
                                  icon: Icons.eco_outlined,
                                  label: 'Recycled',
                                  color: _ecoGreen,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            child,
                          ],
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
    );
  }
}

class _BenefitChip extends StatelessWidget {
  const _BenefitChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Buyer login page (orange shopping theme).
class CustomerLoginScreen extends StatefulWidget {
  const CustomerLoginScreen({super.key});

  @override
  State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
}

class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!_isValidEmail(email)) {
      _showMessage(context, 'Please enter a valid email address');
      return;
    }
    if (password.length < 6) {
      _showMessage(context, 'Password must be at least 6 characters');
      return;
    }
    setState(() => isLoading = true);
    final error = await AuthService.login(
      email: email,
      password: password,
      role: UserRole.customer,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error == null) {
      _goHome(context);
    } else {
      _showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CustomerShell(
      headline: 'Welcome back, shopper',
      subtitle: 'Login to continue shopping smart and saving more.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.email_outlined,
              accent: _energyOrange,
            ),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: passwordController,
            label: 'Password',
            hint: 'Enter your password',
            accent: _energyOrange,
            obscure: obscurePassword,
            autofillHints: const [AutofillHints.password],
            onToggle: () => setState(() => obscurePassword = !obscurePassword),
            onSubmitted: _login,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  () => _showForgotPassword(
                    context,
                    emailController.text,
                    _energyOrange,
                  ),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: _energyOrange),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _PrimaryButton(
            label: 'Login & Start Shopping',
            color: _energyOrange,
            isLoading: isLoading,
            onPressed: _login,
          ),
          const SizedBox(height: 12),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('New here?'),
                TextButton(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerRegisterScreen(),
                        ),
                      ),
                  child: const Text(
                    'Create customer account',
                    style: TextStyle(
                      color: _ecoGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SellerLoginScreen(),
                    ),
                  ),
              icon: const Icon(Icons.storefront, color: _deepNavy),
              label: const Text(
                'Are you a seller? Seller Login',
                style: TextStyle(color: _deepNavy, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Buyer register page (orange shopping theme).
class CustomerRegisterScreen extends StatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  State<CustomerRegisterScreen> createState() => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState extends State<CustomerRegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (name.length < 3) {
      _showMessage(context, 'Please enter your full name');
      return;
    }
    if (!_isValidEmail(email)) {
      _showMessage(context, 'Please enter a valid email address');
      return;
    }
    if (password.length < 6) {
      _showMessage(context, 'Password must be at least 6 characters');
      return;
    }
    if (password != confirmPasswordController.text) {
      _showMessage(context, 'Passwords do not match');
      return;
    }
    setState(() => isLoading = true);
    final error = await AuthService.register(
      name: name,
      email: email,
      password: password,
      role: UserRole.customer,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error == null) {
      _goHome(context);
    } else {
      _showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _CustomerShell(
      headline: 'Create your shopping account',
      subtitle:
          'Join Recart mart and choose smart: new, used, '
          'refurbished or recycled.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: nameController,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Full Name',
              hint: 'Enter your name',
              icon: Icons.person_outline,
              accent: _energyOrange,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.email_outlined,
              accent: _energyOrange,
            ),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: passwordController,
            label: 'Password',
            hint: 'Create a password',
            accent: _energyOrange,
            obscure: obscurePassword,
            onToggle: () => setState(() => obscurePassword = !obscurePassword),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Repeat your password',
            accent: _energyOrange,
            obscure: obscureConfirmPassword,
            autofillHints: const [AutofillHints.newPassword],
            onToggle:
                () => setState(
                  () => obscureConfirmPassword = !obscureConfirmPassword,
                ),
            onSubmitted: _register,
          ),
          const SizedBox(height: 22),
          _PrimaryButton(
            label: 'Create Customer Account',
            color: _energyOrange,
            isLoading: isLoading,
            onPressed: _register,
          ),
          const SizedBox(height: 12),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Already have an account?'),
                TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text(
                    'Customer Login',
                    style: TextStyle(
                      color: _energyOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SellerRegisterScreen(),
                    ),
                  ),
              icon: const Icon(Icons.storefront, color: _deepNavy),
              label: const Text(
                'Want to sell? Open a store',
                style: TextStyle(color: _deepNavy, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark deep-navy + eco-green "Seller Center" shell shared by the two
/// seller pages. Deliberately a different layout from the customer
/// pages: left-aligned, storefront hero, vertical benefits list.
class _SellerShell extends StatelessWidget {
  const _SellerShell({
    required this.headline,
    required this.subtitle,
    required this.child,
  });

  final String headline;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _deepNavy,
      body: Stack(
        children: [
          Positioned(
            top: -110,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: _ecoGreen.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -130,
            left: -90,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: _energyOrange.withValues(alpha: 0.20),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                          Image.asset(
                            'lib/assets/images/logo.png',
                            width: 44,
                            height: 44,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: _brandName(
                                first: Colors.white,
                                fontSize: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: _ecoGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.storefront,
                          size: 42,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'SELLER CENTER',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.4,
                          color: _ecoGreen,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        headline,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const _SellerBenefit(
                        icon: Icons.inventory_2_outlined,
                        text: 'Manage your listings from your dashboard',
                      ),
                      const _SellerBenefit(
                        icon: Icons.groups_outlined,
                        text: 'Reach buyers looking for smart deals',
                      ),
                      const _SellerBenefit(
                        icon: Icons.recycling,
                        text: 'Sell used & recycled items, less waste',
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerBenefit extends StatelessWidget {
  const _SellerBenefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _ecoGreen.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: _ecoGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seller login page (dark Seller Center theme).
class SellerLoginScreen extends StatefulWidget {
  const SellerLoginScreen({super.key});

  @override
  State<SellerLoginScreen> createState() => _SellerLoginScreenState();
}

class _SellerLoginScreenState extends State<SellerLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!_isValidEmail(email)) {
      _showMessage(context, 'Please enter a valid email address');
      return;
    }
    if (password.length < 6) {
      _showMessage(context, 'Password must be at least 6 characters');
      return;
    }
    setState(() => isLoading = true);
    final error = await AuthService.login(
      email: email,
      password: password,
      role: UserRole.seller,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error == null) {
      _goHome(context);
    } else {
      _showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SellerShell(
      headline: 'Welcome back, seller',
      subtitle: 'Login to your store dashboard and manage your products.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Store Email',
              hint: 'Enter your store email',
              icon: Icons.storefront_outlined,
              accent: _ecoGreen,
            ),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: passwordController,
            label: 'Password',
            hint: 'Enter your password',
            accent: _ecoGreen,
            obscure: obscurePassword,
            autofillHints: const [AutofillHints.password],
            onToggle: () => setState(() => obscurePassword = !obscurePassword),
            onSubmitted: _login,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed:
                  () => _showForgotPassword(
                    context,
                    emailController.text,
                    _ecoGreen,
                  ),
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: _ecoGreen),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _PrimaryButton(
            label: 'Login to Seller Center',
            color: _ecoGreen,
            isLoading: isLoading,
            onPressed: _login,
          ),
          const SizedBox(height: 12),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('No store yet?'),
                TextButton(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SellerRegisterScreen(),
                        ),
                      ),
                  child: const Text(
                    'Open your store',
                    style: TextStyle(
                      color: _ecoGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerLoginScreen(),
                    ),
                  ),
              icon: const Icon(Icons.shopping_bag, color: _energyOrange),
              label: const Text(
                'Shopping? Customer Login',
                style: TextStyle(color: _deepNavy, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seller register page (dark Seller Center theme, with Store Name).
class SellerRegisterScreen extends StatefulWidget {
  const SellerRegisterScreen({super.key});

  @override
  State<SellerRegisterScreen> createState() => _SellerRegisterScreenState();
}

class _SellerRegisterScreenState extends State<SellerRegisterScreen> {
  final nameController = TextEditingController();
  final storeNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    storeNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = nameController.text.trim();
    final storeName = storeNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (name.length < 3) {
      _showMessage(context, 'Please enter your full name');
      return;
    }
    if (storeName.length < 2) {
      _showMessage(context, 'Please enter your store name');
      return;
    }
    if (!_isValidEmail(email)) {
      _showMessage(context, 'Please enter a valid email address');
      return;
    }
    if (password.length < 6) {
      _showMessage(context, 'Password must be at least 6 characters');
      return;
    }
    if (password != confirmPasswordController.text) {
      _showMessage(context, 'Passwords do not match');
      return;
    }
    setState(() => isLoading = true);
    final error = await AuthService.register(
      name: name,
      email: email,
      password: password,
      role: UserRole.seller,
      storeName: storeName,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error == null) {
      _goHome(context);
    } else {
      _showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SellerShell(
      headline: 'Open your store',
      subtitle:
          'Create a seller account and start selling new, used, '
          'refurbished & recycled products.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: storeNameController,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Store Name',
              hint: 'e.g. Nour Store',
              icon: Icons.storefront_outlined,
              accent: _ecoGreen,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Your Full Name',
              hint: 'Enter your name',
              icon: Icons.person_outline,
              accent: _ecoGreen,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              label: 'Store Email',
              hint: 'Enter your store email',
              icon: Icons.email_outlined,
              accent: _ecoGreen,
            ),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: passwordController,
            label: 'Password',
            hint: 'Create a password',
            accent: _ecoGreen,
            obscure: obscurePassword,
            onToggle: () => setState(() => obscurePassword = !obscurePassword),
          ),
          const SizedBox(height: 16),
          _PasswordField(
            controller: confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Repeat your password',
            accent: _ecoGreen,
            obscure: obscureConfirmPassword,
            autofillHints: const [AutofillHints.newPassword],
            onToggle:
                () => setState(
                  () => obscureConfirmPassword = !obscureConfirmPassword,
                ),
            onSubmitted: _register,
          ),
          const SizedBox(height: 22),
          _PrimaryButton(
            label: 'Create Seller Account',
            color: _ecoGreen,
            isLoading: isLoading,
            onPressed: _register,
          ),
          const SizedBox(height: 12),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Already have a store?'),
                TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text(
                    'Seller Login',
                    style: TextStyle(
                      color: _ecoGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 28),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerRegisterScreen(),
                    ),
                  ),
              icon: const Icon(Icons.shopping_bag, color: _energyOrange),
              label: const Text(
                'Shopping? Customer account',
                style: TextStyle(color: _deepNavy, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
