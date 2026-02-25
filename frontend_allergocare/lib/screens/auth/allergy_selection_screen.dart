import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../user/patient_dashboard.dart';


class AllergySelectionScreen extends StatefulWidget {
  final String email;
  const AllergySelectionScreen({super.key, required this.email});

  @override
  State<AllergySelectionScreen> createState() => _AllergySelectionScreenState();
}

class _AllergySelectionScreenState extends State<AllergySelectionScreen> {
  final List<Map<String, dynamic>> _allergies = [
    {"name": "Gluten", "icon": "🍞"},
    {"name": "Lactose", "icon": "🥛"},
    {"name": "Arachides", "icon": "🥜"},
    {"name": "Œufs", "icon": "🥚"},
    {"name": "Poissons", "icon": "🐟"},
    {"name": "Noix", "icon": "🥥"},
  ];

  final List<String> _selectedAllergies = [];
  bool _isSaving = false;

  void _submitAllergies() async {
    if (_selectedAllergies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Choisissez au moins une option")));
      return;
    }
    setState(() => _isSaving = true);

    bool success = await AuthService().updateAllergies(
      email: widget.email,
      allergies: _selectedAllergies,
    );

    setState(() => _isSaving = false);

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PatientDashboard()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Erreur serveur"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text("Personnalisation",
                  style: GoogleFonts.poppins(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text("Sélectionnez vos restrictions",
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.builder(
                  // Utilisation d'un ratio plus petit pour des cartes moins hautes
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, 
                    crossAxisSpacing: 12, 
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0, // 1.0 rend les cartes parfaitement carrées et plus petites
                  ),
                  itemCount: _allergies.length,
                  itemBuilder: (context, index) {
                    final item = _allergies[index];
                    final isSelected = _selectedAllergies.contains(item['name']);
                    
                    return GestureDetector(
                      onTap: () => setState(() => isSelected
                          ? _selectedAllergies.remove(item['name'])
                          : _selectedAllergies.add(item['name'])),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF00C853) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF00C853) : Colors.grey.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item['icon'], style: const TextStyle(fontSize: 24)), // Icône plus petite
                            const SizedBox(height: 5),
                            Text(
                              item['name'],
                              style: GoogleFonts.poppins(
                                fontSize: 11, // Texte plus petit pour le format compact
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _submitAllergies,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Enregistrer", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}