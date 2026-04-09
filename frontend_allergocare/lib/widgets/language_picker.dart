import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:frontend_allergocare/providers/locale_provider.dart';
import 'package:frontend_allergocare/l10n/app_localizations.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final t = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,
      title: Text(
        t.selectLanguage,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF50A5D5),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageOption(
              context,
              'English',
              'en',
              localeProvider.locale.languageCode == 'en',
              () {
                localeProvider.setLocale(const Locale('en'));
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),
            _languageOption(
              context,
              'Français',
              'fr',
              localeProvider.locale.languageCode == 'fr',
              () {
                localeProvider.setLocale(const Locale('fr'));
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 12),
            _languageOption(
              context,
              'العربية',
              'ar',
              localeProvider.locale.languageCode == 'ar',
              () {
                localeProvider.setLocale(const Locale('ar'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget _languageOption(
    BuildContext context,
    String language,
    String code,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF50A5D5).withOpacity(0.1) : Colors.grey[100],
          border: Border.all(
            color: isSelected ? const Color(0xFF50A5D5) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              language,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF50A5D5) : Colors.grey[700],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF50A5D5), size: 20),
          ],
        ),
      ),
    );
  }
}
