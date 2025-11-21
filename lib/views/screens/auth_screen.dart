import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
// import 'package:provider/provider.dart';
// import 'package:google_fonts/google_fonts.dart';
import '../../controllers/language_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_input.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool showPassword = false;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final authController = Provider.of<AuthController>(context, listen: false);
      bool success;

      if (isLogin) {
        success = await authController.signIn(
          email: emailController.text.trim(),
          password: passwordController.text,
        );
      } else {
        success = await authController.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          name: nameController.text.trim(),
          phone: phoneController.text.trim(),
        );
      }

      if (success && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authController.errorMessage ?? 'An error occurred'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final langController = Provider.of<LanguageController>(context);
    final authController = Provider.of<AuthController>(context);
    final t = langController.translations;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppConstants.lightGreen,
              AppConstants.lightYellow,
              AppConstants.lightGreen,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Back Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(t['selectLanguage']!),
                      style: TextButton.styleFrom(
                        foregroundColor: AppConstants.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.eco, size: 40, color: AppConstants.primaryGreen),
                      Icon(Icons.wifi, size: 32, color: AppConstants.accentYellow),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t['appName']!,
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryGreen,
                    ),
                  ),
                  Text(
                    t['tagline']!,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppConstants.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Auth Card
                  Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Toggle Buttons
                          Row(
                            children: [
                              Expanded(
                                child: _ToggleButton(
                                  text: t['login']!,
                                  isSelected: isLogin,
                                  onTap: () => setState(() => isLogin = true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _ToggleButton(
                                  text: t['signup']!,
                                  isSelected: !isLogin,
                                  onTap: () => setState(() => isLogin = false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Form Fields
                          if (!isLogin) ...[
                            CustomInput(
                              controller: nameController,
                              hint: t['name']!,
                              icon: Icons.person_outline,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomInput(
                              controller: phoneController,
                              hint: t['phone']!,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Phone is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                          ],

                          CustomInput(
                            controller: emailController,
                            hint: t['email']!,
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Email is required';
                              }
                              if (!value.contains('@')) {
                                return 'Invalid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          CustomInput(
                            controller: passwordController,
                            hint: t['password']!,
                            icon: Icons.lock_outline,
                            isPassword: true,
                            showPassword: showPassword,
                            onTogglePassword: () {
                              setState(() => showPassword = !showPassword);
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password is required';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),

                          if (isLogin) ...[
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                child: Text(
                                  t['forgotPassword']!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppConstants.primaryGreen,
                                  ),
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),

                          // Submit Button
                          CustomButton(
                            text: isLogin ? t['loginButton']! : t['signupButton']!,
                            onPressed: _handleSubmit,
                            isLoading: authController.isLoading,
                          ),

                          const SizedBox(height: 16),

                          // Switch Auth Mode
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isLogin ? t['noAccount']! : t['haveAccount']!,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() => isLogin = !isLogin),
                                child: Text(
                                  isLogin ? t['signup']! : t['login']!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.primaryGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryGreen : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }
}