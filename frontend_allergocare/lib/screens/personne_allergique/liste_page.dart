import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ListePage extends StatelessWidget {
  final String title;
  final List<dynamic> items;
  final String keyLabel;
  final String? subtitleKey;
  final Widget Function(dynamic item)? customBuilder;

  const ListePage({
    super.key,
    required this.title,
    required this.items,
    required this.keyLabel,
    this.subtitleKey,
    this.customBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: items.isEmpty
          ? Center(
              child: Text(
                "Aucun élément trouvé",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                if (customBuilder != null) {
                  return customBuilder!(item);
                }

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      item[keyLabel]?.toString() ?? "Inconnu",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    subtitle: subtitleKey != null
                        ? Text(
                            item[subtitleKey]?.toString() ?? "",
                            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                          )
                        : null,
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                );
              },
            ),
    );
  }
}