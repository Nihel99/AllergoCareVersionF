import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import 'otp_screen.dart';
import '../../respensives/responsive.dart';

class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _formKey = GlobalKey<FormState>();

  // --- PALETTE DE COULEURS ---
  static const Color bleuAllergo = Color(0xFF50A5D5);
  static const Color vertAllergo = Color(0xFF4CAF86);
  static const Color grisClair = Color(0xFFF5F5F5);

  // Controllers communs
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // Controllers Médecin
  final _adresseCabinetController = TextEditingController();
  final _telephoneCabinetController = TextEditingController();
  
  // Controllers Magasin
  final _nomMagasinController = TextEditingController();
  final _adresseMapUrlController = TextEditingController(); // URL Google Maps
  final _telephoneMagasinController = TextEditingController();
  
  // Fichier pour la carte fiscale
  File? _photoCarteFiscaleFile;
  Uint8List? _webImageBytes;
  String? _webImageName;

  String _selectedRole = 'personneAllergique';
  String? _selectedSpecialite;
  bool _isLoading = false;
  bool _showPassword = false;

  // Variables pour les erreurs de validation
  String? _nomError;
  String? _prenomError;
  String? _emailError;
  String? _passwordError;
  String? _specialiteError;
  String? _adresseCabinetError;
  String? _telephoneCabinetError;
  String? _nomMagasinError;
  String? _adresseMapUrlError;
  String? _telephoneMagasinError;
  String? _photoCarteFiscaleError;

  final List<String> _specialites = ['Allergologue', 'Nutritionniste'];

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _adresseCabinetController.dispose();
    _telephoneCabinetController.dispose();
    _nomMagasinController.dispose();
    _adresseMapUrlController.dispose();
    _telephoneMagasinController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    _passwordController.clear();
    _adresseCabinetController.clear();
    _telephoneCabinetController.clear();
    _nomMagasinController.clear();
    _adresseMapUrlController.clear();
    _telephoneMagasinController.clear();
    _photoCarteFiscaleFile = null;
    _webImageBytes = null;
    _webImageName = null;
    _selectedSpecialite = null;
    
    _nomError = null;
    _prenomError = null;
    _emailError = null;
    _passwordError = null;
    _specialiteError = null;
    _adresseCabinetError = null;
    _telephoneCabinetError = null;
    _nomMagasinError = null;
    _adresseMapUrlError = null;
    _telephoneMagasinError = null;
    _photoCarteFiscaleError = null;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    
    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _webImageName = pickedFile.name;
          _photoCarteFiscaleError = null;
        });
      } else {
        setState(() {
          _photoCarteFiscaleFile = File(pickedFile.path);
          _photoCarteFiscaleError = null;
        });
      }
    }
  }

  bool _validateFields() {
    setState(() {
      _nomError = null;
      _prenomError = null;
      _emailError = null;
      _passwordError = null;
      _specialiteError = null;
      _adresseCabinetError = null;
      _telephoneCabinetError = null;
      _nomMagasinError = null;
      _adresseMapUrlError = null;
      _telephoneMagasinError = null;
      _photoCarteFiscaleError = null;
    });

    bool isValid = true;

    // Validation nom
    if (_nomController.text.trim().isEmpty) {
      setState(() => _nomError = "Le nom est requis");
      isValid = false;
    }

    // Validation prénom
    if (_prenomController.text.trim().isEmpty) {
      String message = _selectedRole == 'magasin' 
          ? "Le prénom du responsable est requis" 
          : "Le prénom est requis";
      setState(() => _prenomError = message);
      isValid = false;
    }

    // Validation email
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = "L'email est requis");
      isValid = false;
    } else if (!email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = "Email invalide");
      isValid = false;
    }

    // Validation mot de passe
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _passwordError = "Le mot de passe est requis");
      isValid = false;
    } else if (password.length < 6) {
      setState(() => _passwordError = "6 caractères minimum");
      isValid = false;
    }

    // Validation médecin
    if (_selectedRole == 'medecin') {
      if (_selectedSpecialite == null) {
        setState(() => _specialiteError = "Sélectionnez une spécialité");
        isValid = false;
      }
      
      // ✅ Validation adresse cabinet (lien Google Maps)
      final adresse = _adresseCabinetController.text.trim();
      if (adresse.isEmpty) {
        setState(() => _adresseCabinetError = "L'adresse du cabinet est requise");
        isValid = false;
      } else {
        final isValidMapLink = adresse.startsWith('https://maps.app.goo.gl/') || 
                              adresse.startsWith('https://www.google.com/maps/') ||
                              adresse.startsWith('http://maps.google.com/') ||
                              adresse.startsWith('https://goo.gl/maps/');
        
        if (!isValidMapLink) {
          setState(() => _adresseCabinetError = "L'adresse doit être un lien de partage Google Maps valide");
          isValid = false;
        }
      }
      
      // Validation téléphone (8 chiffres)
      final telephone = _telephoneCabinetController.text.trim().replaceAll(RegExp(r'\s+'), '');
      if (telephone.isEmpty) {
        setState(() => _telephoneCabinetError = "Le téléphone est requis");
        isValid = false;
      } else if (!RegExp(r'^\d{8}$').hasMatch(telephone)) {
        setState(() => _telephoneCabinetError = "Le numéro doit contenir exactement 8 chiffres");
        isValid = false;
      }
    }

    // Validation magasin
    if (_selectedRole == 'magasin') {
      if (_nomMagasinController.text.trim().isEmpty) {
        setState(() => _nomMagasinError = "Le nom du magasin est requis");
        isValid = false;
      }
      
      // Validation URL Google Maps
      final adresseMapUrl = _adresseMapUrlController.text.trim();
      if (adresseMapUrl.isEmpty) {
        setState(() => _adresseMapUrlError = "L'URL Google Maps est requise");
        isValid = false;
      } else if (!adresseMapUrl.startsWith('http')) {
        setState(() => _adresseMapUrlError = "L'URL doit commencer par http:// ou https://");
        isValid = false;
      }
      
      // Validation téléphone (8 chiffres)
      final telephone = _telephoneMagasinController.text.trim().replaceAll(RegExp(r'\s+'), '');
      if (telephone.isEmpty) {
        setState(() => _telephoneMagasinError = "Le téléphone est requis");
        isValid = false;
      } else if (!RegExp(r'^\d{8}$').hasMatch(telephone)) {
        setState(() => _telephoneMagasinError = "Le numéro doit contenir exactement 8 chiffres");
        isValid = false;
      }

      // Validation photo carte fiscale
      if (kIsWeb) {
        if (_webImageBytes == null) {
          setState(() => _photoCarteFiscaleError = "La photo de la carte fiscale est requise");
          isValid = false;
        }
      } else {
        if (_photoCarteFiscaleFile == null) {
          setState(() => _photoCarteFiscaleError = "La photo de la carte fiscale est requise");
          isValid = false;
        }
      }
    }

    return isValid;
  }

  Widget _buildImagePreview() {
    if (kIsWeb) {
      if (_webImageBytes != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            _webImageBytes!,
            height: 100,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        );
      }
    } else {
      if (_photoCarteFiscaleFile != null) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            _photoCarteFiscaleFile!,
            height: 100,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        );
      }
    }
    
    return Icon(
      Icons.cloud_upload_outlined,
      size: 50,
      color: Colors.grey[400],
    );
  }

  String _getFileName() {
    if (kIsWeb) {
      return _webImageName ?? '';
    } else {
      return _photoCarteFiscaleFile?.path.split('/').last ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Créer un compte",
                      style: GoogleFonts.poppins(
                        fontSize: Responsive.isTablet(context) ? 35 : 28,
                        fontWeight: FontWeight.bold,
                        color: bleuAllergo,
                      ),
                    ),
                    Text(
                      "Rejoignez la communauté AllergoCare",
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 25),
                    
                    Text("Je suis un...", style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 15),
                    
                    Row(
                      children: [
                        _buildRoleOption("ALLERGIQUE", Icons.person_rounded, 'personneAllergique'),
                        const SizedBox(width: 10),
                        _buildRoleOption("MÉDECIN", Icons.medical_services_rounded, 'medecin'),
                        const SizedBox(width: 10),
                        _buildRoleOption("MAGASIN", Icons.storefront_rounded, 'magasin'),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Champ Nom
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildField(
                          _nomController, 
                          _selectedRole == 'magasin' ? "Nom du responsable" : "Nom", 
                          Icons.person_rounded
                        ),
                        if (_nomError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5, left: 12),
                            child: Text(
                              _nomError!,
                              style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Champ Prénom
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildField(
                          _prenomController, 
                          _selectedRole == 'magasin' ? "Prénom du responsable" : "Prénom", 
                          Icons.person_outline_rounded
                        ),
                        if (_prenomError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5, left: 12),
                            child: Text(
                              _prenomError!,
                              style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Champ Email
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildField(
                          _emailController, 
                          "Email", 
                          Icons.email_outlined, 
                          keyboardType: TextInputType.emailAddress
                        ),
                        if (_emailError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5, left: 12),
                            child: Text(
                              _emailError!,
                              style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 15),
                    
                    // Champ Mot de passe
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPasswordField(_passwordController, "Mot de passe"),
                        if (_passwordError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5, left: 12),
                            child: Text(
                              _passwordError!,
                              style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),

                    // Champs spécifiques au médecin
                    if (_selectedRole == 'medecin') ..._buildMedecinFields(),
                    
                    // Champs spécifiques au magasin
                    if (_selectedRole == 'magasin') ..._buildMagasinFields(),

                    const SizedBox(height: 40),

                    // Bouton d'inscription
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: vertAllergo,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                                "S'inscrire", 
                                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
                              ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, 
      {TextInputType? keyboardType, String? hint}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelStyle: const TextStyle(color: bleuAllergo, fontWeight: FontWeight.bold),
        prefixIcon: Icon(icon, size: 22),
        prefixIconColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.focused) ? bleuAllergo : Colors.grey[400]!),
        filled: true,
        fillColor: grisClair,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bleuAllergo, width: 2),
        ),
      ),
      onChanged: (value) {
        if (label.contains("Nom") && _nomError != null) {
          setState(() => _nomError = null);
        }
        if (label.contains("Prénom") && _prenomError != null) {
          setState(() => _prenomError = null);
        }
        if (label == "Email" && _emailError != null) {
          setState(() => _emailError = null);
        }
        if (label == "Mot de passe" && _passwordError != null) {
          setState(() => _passwordError = null);
        }
        if (label.contains("Téléphone") && _telephoneMagasinError != null) {
          setState(() => _telephoneMagasinError = null);
        }
      },
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      obscureText: !_showPassword,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        floatingLabelStyle: const TextStyle(color: bleuAllergo, fontWeight: FontWeight.bold),
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 22),
        prefixIconColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.focused) ? bleuAllergo : Colors.grey[400]!),
        suffixIcon: IconButton(
          icon: Icon(_showPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: Colors.grey),
          onPressed: () => setState(() => _showPassword = !_showPassword),
        ),
        filled: true,
        fillColor: grisClair,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bleuAllergo, width: 2),
        ),
      ),
      onChanged: (value) {
        if (_passwordError != null) {
          setState(() => _passwordError = null);
        }
      },
    );
  }

  List<Widget> _buildMedecinFields() {
    return [
      const SizedBox(height: 15),
      
      // Spécialité
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdown(
            "Spécialité", 
            _specialites, 
            _selectedSpecialite, 
            (val) {
              setState(() => _selectedSpecialite = val);
              if (_specialiteError != null) setState(() => _specialiteError = null);
            }
          ),
          if (_specialiteError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _specialiteError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // ✅ Adresse cabinet avec validation lien Google Maps
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(
            _adresseCabinetController, 
            "URL Google Maps", 
            Icons.map_outlined,
            hint: ""
          ),
          if (_adresseCabinetError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _adresseCabinetError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
          // Petit texte d'aide
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              "Partagez votre localisation depuis Google Maps",
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Téléphone cabinet (8 chiffres)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(
            _telephoneCabinetController, 
            "Téléphone", 
            Icons.phone_android_rounded, 
            keyboardType: TextInputType.phone,
            hint: ""
          ),
          if (_telephoneCabinetError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _telephoneCabinetError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildMagasinFields() {
    return [
      const SizedBox(height: 15),
      
      // Nom du magasin
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_nomMagasinController, "Nom du magasin", Icons.store_mall_directory_outlined),
          if (_nomMagasinError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _nomMagasinError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // URL Google Maps
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(
            _adresseMapUrlController, 
            "URL Google Maps", 
            Icons.map_outlined,
            hint: ""
          ),
          if (_adresseMapUrlError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _adresseMapUrlError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Téléphone magasin (8 chiffres)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(
            _telephoneMagasinController, 
            "Téléphone", 
            Icons.phone_android_rounded, 
            keyboardType: TextInputType.phone,
            hint: ""
          ),
          if (_telephoneMagasinError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _telephoneMagasinError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),

      const SizedBox(height: 15),

      // Carte fiscale
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Carte d'identification fiscale",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: grisClair,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _photoCarteFiscaleError != null ? Colors.red : Colors.grey[200]!,
              ),
            ),
            child: Column(
              children: [
                if ((kIsWeb && _webImageBytes != null) || (!kIsWeb && _photoCarteFiscaleFile != null))
                  Column(
                    children: [
                      _buildImagePreview(),
                      const SizedBox(height: 10),
                      Text(
                        "Fichier: ${_getFileName()}",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
                else
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 50,
                    color: Colors.grey[400],
                  ),
                
                const SizedBox(height: 10),
                
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(
                    _getFileName().isEmpty 
                        ? "Choisir une photo" 
                        : "Changer la photo",
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: bleuAllergo,
                    side: BorderSide(color: bleuAllergo),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_photoCarteFiscaleError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _photoCarteFiscaleError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    ];
  }

  Widget _buildRoleOption(String label, IconData icon, String role) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
            _resetForm();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: isSelected ? bleuAllergo : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? bleuAllergo : Colors.grey[300]!, width: 2),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey[600], size: 24),
              const SizedBox(height: 6),
              Text(
                label, 
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10, 
                  fontWeight: FontWeight.bold, 
                  color: isSelected ? Colors.white : Colors.grey[600]
                )
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String hint, List<String> items, String? selectedValue, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: grisClair,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          hint: Text(hint, style: GoogleFonts.poppins(fontSize: 14)),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: bleuAllergo),
          items: items.map((String item) => 
            DropdownMenuItem(
              value: item, 
              child: Text(item, style: GoogleFonts.poppins(fontSize: 14))
            )
          ).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!_validateFields()) {
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      AuthService auth = AuthService();
      bool success = false;
      
      if (_selectedRole == 'personneAllergique') {
        success = await auth.inscrirePersonneAllergique(
          nom: _nomController.text.trim(), 
          prenom: _prenomController.text.trim(), 
          email: _emailController.text.trim(), 
          motDePasse: _passwordController.text.trim()
        );
        
        if (success && mounted) {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => OTPScreen(
              email: _emailController.text.trim(), 
              type: _selectedRole
            )
          ));
        }
      } 
      else if (_selectedRole == 'medecin') {
        success = await auth.inscrireMedecin(
          nom: _nomController.text.trim(), 
          prenom: _prenomController.text.trim(), 
          email: _emailController.text.trim(), 
          motDePasse: _passwordController.text.trim(), 
          specialite: _selectedSpecialite!, 
          adresseCabinet: _adresseCabinetController.text.trim(), 
          telephoneCabinet: _telephoneCabinetController.text.trim()
        );
        
        if (success && mounted) {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => OTPScreen(
              email: _emailController.text.trim(), 
              type: _selectedRole
            )
          ));
        }
      } 
      else if (_selectedRole == 'magasin') {
        try {
          if (kIsWeb) {
            success = await auth.inscrireMagasinWeb(
              nomresponsable: _nomController.text.trim(), 
              prenomresponsable: _prenomController.text.trim(), 
              email: _emailController.text.trim(), 
              motDePasse: _passwordController.text.trim(), 
              nomMagasin: _nomMagasinController.text.trim(),
              adresseMapUrl: _adresseMapUrlController.text.trim(),
              telephoneMagasin: _telephoneMagasinController.text.trim(),
              imageBytes: _webImageBytes!,
              imageName: _webImageName ?? 'carte_fiscale.jpg',
            );
          } else {
            success = await auth.inscrireMagasin(
              nomresponsable: _nomController.text.trim(), 
              prenomresponsable: _prenomController.text.trim(), 
              email: _emailController.text.trim(), 
              motDePasse: _passwordController.text.trim(), 
              nomMagasin: _nomMagasinController.text.trim(),
              adresseMapUrl: _adresseMapUrlController.text.trim(),
              telephoneMagasin: _telephoneMagasinController.text.trim(),
              photoCarteFiscale: _photoCarteFiscaleFile!,
            );
          }
          
          if (success && mounted) {
            Navigator.push(context, MaterialPageRoute(
              builder: (context) => OTPScreen(
                email: _emailController.text.trim(), 
                type: _selectedRole
              )
            ));
          }
        } catch (e) {
          setState(() => _isLoading = false);
          
          String errorMessage = e.toString();
          if (errorMessage.startsWith('Exception: ')) {
            errorMessage = errorMessage.substring(11);
          }
          
          if (errorMessage.contains("Email déjà utilisé")) {
            setState(() => _emailError = "Cet email est déjà utilisé");
          } else if (errorMessage.contains("photo") || errorMessage.contains("carte")) {
            setState(() => _photoCarteFiscaleError = "Erreur avec la photo de la carte fiscale");
          } else if (errorMessage.contains("téléphone") || errorMessage.contains("8 chiffres")) {
            setState(() => _telephoneMagasinError = "Le numéro doit contenir 8 chiffres");
          } else {
            _showSnackBar(errorMessage, Colors.red);
          }
          return;
        }
      }

      if (!success && mounted) {
        setState(() => _isLoading = false);
        _showSnackBar("Erreur d'inscription", Colors.red);
      }
      
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("Erreur de connexion au serveur", Colors.red);
    }
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}