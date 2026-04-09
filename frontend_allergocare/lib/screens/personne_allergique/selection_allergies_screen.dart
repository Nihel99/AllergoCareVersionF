import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../models/allergie.dart';
import '../../services/allergie_service.dart';
import '../auth/en_attente_approbation_screen.dart';

class SelectionAllergiesScreen extends StatefulWidget {
  final String email;
  const SelectionAllergiesScreen({super.key, required this.email});

  @override
  State<SelectionAllergiesScreen> createState() => _SelectionAllergiesScreenState();
}

class _SelectionAllergiesScreenState extends State<SelectionAllergiesScreen> {
  final List<String> _selected = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Responsive.isMobile(context) ? Colors.white : const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: Text(
          "Les allergies alimentaires", 
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4CAF86),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
            margin: const EdgeInsets.all(24),
            padding: EdgeInsets.all(Responsive.isMobile(context) ? 10 : 30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: Responsive.isMobile(context) 
                ? [] 
                : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Sélectionnez les substances auxquelles vous êtes sensible pour personnaliser votre profil.",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF50A5D5),
                  ),
                ),

                const SizedBox(height: 30),
                
                // Grille d'allergies sous forme de Chips
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: Allergie.allergiesListe.map((a) => _buildAllergieChip(a)).toList(),
                ),
                
                const SizedBox(height: 25),
                
                // ✅ MESSAGE DÉPLACÉ AU-DESSUS DU BOUTON
                if (_selected.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20), // Espace avant le bouton
                    child: Center(
                      child: Text(
                        "Veuillez sélectionner au moins une allergie !",
                        style: GoogleFonts.poppins(
                          fontSize: 12, 
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                
                // Bouton
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _selected.isEmpty || _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF86), 
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20, 
                            width: 20, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          )
                        : Text(
                            "Mon profil allergique", 
                            style: GoogleFonts.poppins(
                              fontSize: 16, 
                              fontWeight: FontWeight.bold
                            )
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAllergieChip(Allergie a) {
    bool isSelected = _selected.contains(a.nom);
    return FilterChip(
      label: Text("${a.icone} ${a.nom}"),
      labelStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? Colors.white : Colors.black87,
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selected.add(a.nom);
          } else {
            _selected.remove(a.nom);
          }
        });
      },
      selectedColor: const Color(0xFF4CAF86), 
      checkmarkColor: Colors.white,
      backgroundColor: Colors.grey[100],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isSelected ? const Color(0xFF4CAF86) : Colors.grey[300]!,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  Future<void> _save() async {
    if (_selected.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      // 1. On transforme la sélection en minuscules (ex: "Lactose" -> "lactose")
      // C'est CRUCIAL pour que le dictionnaire du scanner fonctionne.
      List<String> selectedLower = _selected.map((e) => e.toLowerCase()).toList();

      // 2. Appel au service pour sauvegarder dans le téléphone ET dans MongoDB
      // On passe l'email reçu dans le constructeur (widget.email)
      bool success = await AllergieService.saveAllergies(selectedLower, widget.email);

      // Petit délai pour l'expérience utilisateur
      await Future.delayed(const Duration(milliseconds: 600));

      if (mounted) {
        setState(() => _isLoading = false);

        if (success) {
          // 3. Navigation vers l'écran d'attente d'approbation
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => EnAttenteApprobationScreen(email: widget.email, type: 'personneAllergique')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Impossible de mettre à jour les allergies. Réessayez.")),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de l'enregistrement : $e")),
        );
      }
    }
  }
}