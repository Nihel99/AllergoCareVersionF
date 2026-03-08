import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/recette.dart';

class DetailsRecetteScreen extends StatelessWidget {
  final Recette recette;
  
  const DetailsRecetteScreen({super.key, required this.recette});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recette.titre),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recette.imageUrl.isNotEmpty)
              Image.network(recette.imageUrl),
            const SizedBox(height: 16),
            Text('Ingrédients', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ...recette.ingredients.map((ing) => Text('• $ing')),
            const SizedBox(height: 16),
            Text('Étapes', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            ...recette.etapes.asMap().entries.map((e) => 
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${e.key + 1}. ${e.value}'),
              )
            ),
          ],
        ),
      ),
    );
  }
}