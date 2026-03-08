import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/magasin.dart';
import '../../services/magasin_service.dart';
import '../../respensives/responsive.dart';

class ProfilMagasinScreen extends StatefulWidget {
  final String email;
  final String magasinId;
  const ProfilMagasinScreen({super.key, required this.email, required this.magasinId});

  @override
  State<ProfilMagasinScreen> createState() => _ProfilMagasinScreenState();
}

class _ProfilMagasinScreenState extends State<ProfilMagasinScreen> {
  final MagasinService _magasinService = MagasinService();
  Magasin? _magasin;
  bool _isLoading = true;
  bool _isEditing = false;

  // Pour le logo
  File? _logoFile;
  bool _isChangingLogo = false;

  final _formKey = GlobalKey<FormState>();
  final _nomResponsableController = TextEditingController();
  final _prenomResponsableController = TextEditingController();
  final _nomMagasinController = TextEditingController(); // Changé de nomBoutiqueController
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final _emailMagasinController = TextEditingController(); // Nouveau champ

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  @override
  void dispose() {
    _nomResponsableController.dispose();
    _prenomResponsableController.dispose();
    _nomMagasinController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    _emailMagasinController.dispose();
    super.dispose();
  }

  Future<void> _chargerProfil() async {
    setState(() => _isLoading = true);
    final magasin = await _magasinService.getProfilMagasin(widget.magasinId);
    
    if (mounted) {
      setState(() {
        _magasin = magasin;
        if (magasin != null) {
          _nomResponsableController.text = magasin.nomresponsable;
          _prenomResponsableController.text = magasin.prenomresponsable;
          _nomMagasinController.text = magasin.nomMagasin;
          _telephoneController.text = magasin.telephoneMagasin;
          _adresseController.text = magasin.adresseMagasin;
          _emailMagasinController.text = magasin.emailMagasin;
        }
        _isLoading = false;
      });
    }
  }

  // Fonction pour choisir un logo
  Future<void> _choisirLogo() async {
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _logoFile = File(pickedFile.path);
          _isChangingLogo = true;
        });
        _showMessage("✅ Logo sélectionné avec succès !", const Color(0xFF4CAF86));
      }
    } catch (e) {
      debugPrint("Erreur choix logo: $e");
      _showMessage("❌ Erreur lors de la sélection", Colors.red);
    }
  }

  Future<void> _sauvegarderProfil() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updates = {
      'nomresponsable': _nomResponsableController.text.trim(),
      'prenomresponsable': _prenomResponsableController.text.trim(),
      'nomMagasin': _nomMagasinController.text.trim(),
      'telephoneMagasin': _telephoneController.text.trim(),
      'adresseMagasin': _adresseController.text.trim(),
      'emailMagasin': _emailMagasinController.text.trim(),
    };

    Map<String, dynamic>? resultat;
    
    if (_logoFile != null) {
      // Upload du logo d'abord
      final logoResult = await _magasinService.uploadLogo(
        magasinId: widget.magasinId,
        logoFile: _logoFile!,
      );
      
      if (logoResult != null && logoResult['success'] == true) {
        // Puis mise à jour du profil
        resultat = await _magasinService.mettreAJourProfil(
          magasinId: widget.magasinId,
          updates: updates,
        );
        
        // Notifier que le logo a changé pour mettre à jour le header
        if (mounted) {
          Navigator.pop(context, true); // true = logo modifié
        }
      } else {
        resultat = {'success': false};
      }
    } else {
      resultat = await _magasinService.mettreAJourProfil(
        magasinId: widget.magasinId,
        updates: updates,
      );
    }

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (resultat != null && resultat['success'] == true) {
      await _chargerProfil();
      setState(() {
        _isEditing = false;
        _logoFile = null;
        _isChangingLogo = false;
      });
      _showMessage("✅ Profil mis à jour avec succès !", const Color(0xFF4CAF86));
    } else {
      _showMessage("❌ Erreur lors de la mise à jour", Colors.red);
    }
  }

  void _showMessage(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF86)))
        : _magasin == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 60, color: Colors.grey[400]),
                    const SizedBox(height: 15),
                    Text(
                      "Erreur de chargement",
                      style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _chargerProfil,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text("Réessayer", style: GoogleFonts.poppins()),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // HEADER
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 12 : 16, 
                      isMobile ? 8 : 12,
                      isMobile ? 12 : 16, 
                      isMobile ? 8 : 12
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Barre de navigation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Bouton retour
                            GestureDetector(
                              onTap: () => Navigator.pop(context, _isChangingLogo),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                            
                            // Titre
                            Text(
                              "Mon Profil",
                              style: GoogleFonts.poppins(
                                fontSize: Responsive.fontSize(
                                  context: context,
                                  mobile: 16,
                                  tablet: 18,
                                  desktop: 20,
                                ),
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            
                            // Bouton d'édition
                            if (!_isEditing && _magasin != null)
                              GestureDetector(
                                onTap: () => setState(() => _isEditing = true),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: 26),
                          ],
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Avatar avec logo
                        Stack(
                          children: [
                            Container(
                              width: isMobile ? 60 : 70,
                              height: isMobile ? 60 : 70,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: _isChangingLogo && _logoFile != null
                                ? ClipOval(
                                    child: Image.file(
                                      _logoFile!,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : _magasin!.logoUrl != null && _magasin!.logoUrl!.isNotEmpty
                                    ? ClipOval(
                                        child: Image.network(
                                          _magasin!.logoUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Center(
                                              child: Text(
                                                _magasin!.nomMagasin.isNotEmpty 
                                                  ? _magasin!.nomMagasin[0].toUpperCase()
                                                  : "M",
                                                style: GoogleFonts.poppins(
                                                  fontSize: isMobile ? 24 : 28,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFF4CAF86),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          _magasin!.nomMagasin.isNotEmpty 
                                            ? _magasin!.nomMagasin[0].toUpperCase()
                                            : "M",
                                          style: GoogleFonts.poppins(
                                            fontSize: isMobile ? 24 : 28,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF4CAF86),
                                          ),
                                        ),
                                      ),
                            ),
                            if (_isEditing)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: _choisirLogo,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4CAF86),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: isMobile ? 14 : 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Nom du magasin
                        Text(
                          _magasin!.nomMagasin,
                          style: GoogleFonts.poppins(
                            fontSize: Responsive.fontSize(
                              context: context,
                              mobile: 16,
                              tablet: 18,
                              desktop: 20,
                            ),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        
                        if (_isChangingLogo && _logoFile != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Nouveau logo",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: isMobile ? 10 : 11,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // CONTENU PRINCIPAL
                  Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isEditing) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                width: 3,
                                height: isMobile ? 18 : 20,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4CAF86),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Modifier le profil",
                                style: GoogleFonts.poppins(
                                  fontSize: Responsive.fontSize(
                                    context: context,
                                    mobile: 15,
                                    tablet: 16,
                                    desktop: 17,
                                  ),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildEditForm(isMobile),
                        ] else ...[
                          const SizedBox(height: 8),
                          _buildInfoSection(isMobile),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Informations générales
        _buildSectionTitle("Informations générales", Icons.info_outline, isMobile),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.person_outline,
          title: "Responsable",
          value: "${_magasin!.prenomresponsable} ${_magasin!.nomresponsable}",
          isMobile: isMobile,
        ),
        const SizedBox(height: 10),
        _buildInfoCard(
          icon: Icons.store_outlined,
          title: "Nom du magasin",
          value: _magasin!.nomMagasin,
          isMobile: isMobile,
        ),
        const SizedBox(height: 10),
        _buildInfoCard(
          icon: Icons.category_outlined,
          title: "Type de magasin",
          value: _magasin!.typeMagasin,
          isMobile: isMobile,
        ),

        const SizedBox(height: 20),

        // Section Contact
        _buildSectionTitle("Coordonnées", Icons.contact_phone_outlined, isMobile),
        const SizedBox(height: 12),
        _buildInfoCard(
          icon: Icons.email_outlined,
          title: "Email magasin",
          value: _magasin!.emailMagasin,
          isLink: true,
          isMobile: isMobile,
        ),
        const SizedBox(height: 10),
        _buildInfoCard(
          icon: Icons.phone_outlined,
          title: "Téléphone",
          value: _magasin!.telephoneMagasin,
          isMobile: isMobile,
        ),
        const SizedBox(height: 10),
        _buildInfoCard(
          icon: Icons.location_on_outlined,
          title: "Adresse",
          value: _magasin!.adresseMagasin,
          isMobile: isMobile,
        ),

        const SizedBox(height: 20),

        // Statistiques
        _buildSectionTitle("Statistiques", Icons.analytics_outlined, isMobile),
        const SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(isMobile ? 14 : 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF4CAF86).withOpacity(0.1),
                const Color(0xFF50A5D5).withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF4CAF86).withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF86).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: const Color(0xFF4CAF86),
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${_magasin!.produitsActifs}",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4CAF86),
                      ),
                    ),
                    Text(
                      "Produits",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 35,
                width: 1,
                color: Colors.grey[300],
              ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF50A5D5).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.people_outline_rounded,
                        color: const Color(0xFF50A5D5),
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "1.2k",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF50A5D5),
                      ),
                    ),
                    Text(
                      "Économies",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, bool isMobile) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF4CAF86).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF4CAF86)),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 15 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    bool isLink = false,
    required bool isMobile,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF86).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF4CAF86)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: isMobile ? 13 : 14,
                    fontWeight: FontWeight.w600,
                    color: isLink ? const Color(0xFF50A5D5) : Colors.black87,
                    decoration: isLink ? TextDecoration.underline : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(bool isMobile) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildField(
            label: "Nom du responsable",
            controller: _nomResponsableController,
            icon: Icons.person_outline,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: "Prénom du responsable",
            controller: _prenomResponsableController,
            icon: Icons.person_outline,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: "Nom du magasin",
            controller: _nomMagasinController,
            icon: Icons.store_outlined,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: "Email du magasin",
            controller: _emailMagasinController,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: "Téléphone",
            controller: _telephoneController,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildField(
            label: "Adresse",
            controller: _adresseController,
            icon: Icons.location_on_outlined,
            isMobile: isMobile,
          ),
          const SizedBox(height: 20),
          _buildActionButtons(isMobile),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    required bool isMobile,
  }) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.poppins(fontSize: 14),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13),
        hintStyle: GoogleFonts.poppins(color: Colors.grey[400]),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF4CAF86)),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF4CAF86), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "$label est requis";
        }
        if (label == "Email du magasin" && !value.contains('@')) {
          return "Email invalide";
        }
        return null;
      },
    );
  }

  Widget _buildActionButtons(bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                _isEditing = false;
                _logoFile = null;
                _isChangingLogo = false;
                _chargerProfil();
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey[700],
              side: BorderSide(color: Colors.grey[300]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              "Annuler",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: ElevatedButton(
            onPressed: _sauvegarderProfil,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF86),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              elevation: 2,
            ),
            child: Text(
              "Sauvegarder",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}