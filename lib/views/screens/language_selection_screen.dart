import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/language_controller.dart';
import '../../utils/constants.dart';
import '../widgets/language_option.dart';
import '../widgets/custom_button.dart';
import 'auth_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? selectedLanguage;

  final List<Map<String, String>> languages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिंदी'},
    {'code': 'kn', 'name': 'Kannada', 'native': 'ಕನ್ನಡ'},
  ];

  @override
  Widget build(BuildContext context) {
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ✅ Fixed Logo Stack with bounded height
                  SizedBox(
                    height: 100, // Give Stack a finite height
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 0,
                          child: Icon(
                            Icons.eco,
                            size: 64,
                            color: AppConstants.primaryGreen,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: Icon(
                            Icons.wifi,
                            size: 64,
                            color: AppConstants.accentYellow,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    AppConstants.appName,
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryGreen,
                    ),
                  ),
                  Text(
                    AppConstants.tagline,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppConstants.primaryGreen,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Language Card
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
                    child: Column(
                      children: [
                        Icon(
                          Icons.language,
                          size: 48,
                          color: AppConstants.primaryGreen,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select Your Language',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choose your preferred language',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Language Options
                        ...languages.map((lang) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: LanguageOption(
                                code: lang['code']!,
                                name: lang['name']!,
                                native: lang['native']!,
                                isSelected: selectedLanguage == lang['code'],
                                onTap: () {
                                  setState(() {
                                    selectedLanguage = lang['code'];
                                  });
                                },
                              ),
                            )),

                        const SizedBox(height: 24),

                        // Continue Button
                        CustomButton(
                          text: 'Continue →',
                          onPressed: selectedLanguage != null
                              ? () {
                                  Provider.of<LanguageController>(context, listen: false)
                                      .setLanguage(selectedLanguage!);
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const AuthScreen(),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],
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
