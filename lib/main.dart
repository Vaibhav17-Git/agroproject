// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

// Controllers
import 'controllers/language_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/crop_controller.dart';
import 'controllers/market_controller.dart';
import 'controllers/scheme_controller.dart';
import 'controllers/chat_controller.dart';

// Views
import 'views/screens/language_selection_screen.dart';

// Utils
import 'utils/constants.dart';

Future<void> main(dynamic dotenv) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyBiicUBjqiFUFF67qXiAwisGxFF1lHlNMY",
      appId: "1:156665160538:android:b2859629db5dcd8d444963",
      messagingSenderId: "156665160538",
      projectId: "kissan-8a614",
    ),
  );
  Get.put(MarketController());
  Get.put(ChatController());
  Get.put(SchemeController());

  runApp(const AgriSmartApp());
}

class AgriSmartApp extends StatelessWidget {
  const AgriSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageController()),
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => CropController()),
        // ChangeNotifierProvider(create: () => MarketController()),
        //  ChangeNotifierProvider(create: (_) => SchemeController()),
        // ChangeNotifierProvider(create: (_) => ChatController()),
      ],
      child: Consumer<LanguageController>(
        builder: (context, langController, child) {
          return GetMaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primaryColor: AppConstants.primaryGreen,
              scaffoldBackgroundColor: Colors.white,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppConstants.primaryGreen,
                secondary: AppConstants.accentYellow,
              ),
              textTheme: GoogleFonts.poppinsTextTheme(),
              appBarTheme: AppBarTheme(
                backgroundColor: AppConstants.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                titleTextStyle: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppConstants.primaryGreen,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),

              // ✅ FIXED HERE — use CardThemeData instead of CardTheme
              cardTheme: CardThemeData(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),

              useMaterial3: true,
            ),
            home: const LanguageSelectionScreen(),
          );
        },
      ),
    );
  }
}
