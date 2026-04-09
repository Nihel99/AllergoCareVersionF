import 'package:flutter/material.dart';
import 'package:frontend_allergocare/l10n/app_localizations.dart';
import 'package:frontend_allergocare/screens/auth/accueil_screen.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart'; 
import 'package:frontend_allergocare/providers/locale_provider.dart'; // Exemple de chemin

void main() {
  runApp(
    MultiProvider(
      providers: [
        // Injection du provider pour que LanguagePicker le trouve
        ChangeNotifierProvider(create: (_) => LocaleProvider()), 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // On récupère la langue actuelle via le provider
    final provider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'AllergoCare',
      debugShowCheckedModeBanner: false,
      locale: provider.locale, // Utilisation de la locale du provider
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        primaryColor: const Color(0xFF2E7D32),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const AccueilScreen(),
    );
  }
}