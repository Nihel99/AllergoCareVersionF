import 'package:flutter/material.dart';
import '../../services/doctor_service.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final DoctorService _doctorService = DoctorService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Nos Spécialistes"),
        backgroundColor: Colors.red[700],
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _doctorService.getAllDoctors(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.red));
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur de connexion : ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucun médecin disponible pour le moment."));
          }

          final doctors = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              final doc = doctors[index];
              
              // On suppose que ton backend renvoie 'firstName' et 'lastName'
              // Si c'est un seul champ 'fullName', utilise doc['fullName']
              final String nomComplet = "${doc['firstName'] ?? ''} ${doc['lastName'] ?? doc['fullName'] ?? 'Médecin'}";

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.red[50],
                      child: const Icon(Icons.person, color: Colors.red, size: 30),
                    ),
                    title: Text(
                      nomComplet,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        // Affichage de la spécialité
                        Row(
                          children: [
                            const Icon(Icons.medical_services_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              doc['specialty'] ?? 'Spécialité non précisée',
                              style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Affichage de l'adresse du cabinet
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                doc['address'] ?? doc['city'] ?? 'Adresse non disponible',
                                style: const TextStyle(color: Colors.black54),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                    isThreeLine: true,
                    onTap: () {
                      // Action : Voir le profil détaillé ou appeler
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}