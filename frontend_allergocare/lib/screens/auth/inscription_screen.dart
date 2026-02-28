import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

  // Controllers
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _adresseCabinetController = TextEditingController();
  final _telephoneCabinetController = TextEditingController();
  final _numeroPatenteController = TextEditingController();
  final _adresseMagasinController = TextEditingController();
  final _telephoneMagasinController = TextEditingController();
  final _nomBoutiqueController = TextEditingController();

  String _selectedRole = 'personneAllergique';
  String? _selectedSpecialite;
  String? _selectedTypeMagasin;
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
  String? _nomBoutiqueError;
  String? _typeMagasinError;
  String? _numeroPatenteError;
  String? _adresseMagasinError;
  String? _telephoneMagasinError;

  final List<String> _specialites = ['Allergologue', 'Nutritionniste'];
  final List<String> _typesMagasin = ['Grande surface', 'Magasin bio', 'Pharmacie', 'Boutique bio', 'Health food store'];

  @override
  void dispose() {
    for (var controller in [
      _nomController, _prenomController, _emailController, _passwordController,
      _adresseCabinetController, _telephoneCabinetController, _numeroPatenteController,
      _adresseMagasinController, _telephoneMagasinController, _nomBoutiqueController
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _resetForm() {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
    _passwordController.clear();
    _adresseCabinetController.clear();
    _telephoneCabinetController.clear();
    _numeroPatenteController.clear();
    _adresseMagasinController.clear();
    _telephoneMagasinController.clear();
    _nomBoutiqueController.clear();
    _selectedSpecialite = null;
    _selectedTypeMagasin = null;
    
    // Réinitialiser toutes les erreurs
    _nomError = null;
    _prenomError = null;
    _emailError = null;
    _passwordError = null;
    _specialiteError = null;
    _adresseCabinetError = null;
    _telephoneCabinetError = null;
    _nomBoutiqueError = null;
    _typeMagasinError = null;
    _numeroPatenteError = null;
    _adresseMagasinError = null;
    _telephoneMagasinError = null;
  }

  bool _validateFields() {
    setState(() {
      // Réinitialiser toutes les erreurs
      _nomError = null;
      _prenomError = null;
      _emailError = null;
      _passwordError = null;
      _specialiteError = null;
      _adresseCabinetError = null;
      _telephoneCabinetError = null;
      _nomBoutiqueError = null;
      _typeMagasinError = null;
      _numeroPatenteError = null;
      _adresseMagasinError = null;
      _telephoneMagasinError = null;
    });

    bool isValid = true;

    // Validation Nom
    if (_nomController.text.trim().isEmpty) {
      setState(() => _nomError = "Le nom est requis");
      isValid = false;
    }

    // Validation Prénom
    if (_prenomController.text.trim().isEmpty) {
      String message = _selectedRole == 'magasin' 
          ? "Le prénom du responsable est requis" 
          : "Le prénom est requis";
      setState(() => _prenomError = message);
      isValid = false;
    }

    // Validation Email
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = "L'email est requis");
      isValid = false;
    } else if (!email.contains('@') || !email.contains('.')) {
      setState(() => _emailError = "Email invalide");
      isValid = false;
    }

    // Validation Mot de passe
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _passwordError = "Le mot de passe est requis");
      isValid = false;
    } else if (password.length < 6) {
      setState(() => _passwordError = "6 caractères minimum");
      isValid = false;
    }

    // Validation spécifique pour Médecin
    if (_selectedRole == 'medecin') {
      if (_selectedSpecialite == null) {
        setState(() => _specialiteError = "Sélectionnez une spécialité");
        isValid = false;
      }
      if (_adresseCabinetController.text.trim().isEmpty) {
        setState(() => _adresseCabinetError = "L'adresse du cabinet est requise");
        isValid = false;
      }
      if (_telephoneCabinetController.text.trim().isEmpty) {
        setState(() => _telephoneCabinetError = "Le téléphone est requis");
        isValid = false;
      }
    }

    // Validation spécifique pour Magasin
    if (_selectedRole == 'magasin') {
      if (_nomBoutiqueController.text.trim().isEmpty) {
        setState(() => _nomBoutiqueError = "Le nom de la boutique est requis");
        isValid = false;
      }
      
      if (_selectedTypeMagasin == null) {
        setState(() => _typeMagasinError = "Sélectionnez le type de magasin");
        isValid = false;
      }
      
      if (_numeroPatenteController.text.trim().isEmpty) {
        setState(() => _numeroPatenteError = "Le numéro de patente est requis");
        isValid = false;
      }
      
      if (_adresseMagasinController.text.trim().isEmpty) {
        setState(() => _adresseMagasinError = "L'adresse du magasin est requise");
        isValid = false;
      }
      
      if (_telephoneMagasinController.text.trim().isEmpty) {
        setState(() => _telephoneMagasinError = "Le téléphone est requis");
        isValid = false;
      }
    }

    return isValid;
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

                    // Champ Nom avec erreur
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
                    
                    // Champ Prénom avec erreur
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
                    
                    // Champ Email avec erreur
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
                    
                    // Champ Mot de passe avec erreur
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

                    // Champs Dynamiques
                    if (_selectedRole == 'medecin') ..._buildMedecinFields(),
                    if (_selectedRole == 'magasin') ..._buildMagasinFields(),

                    const SizedBox(height: 40),

                    // Bouton S'inscrire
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

  // --- WIDGETS DE SAISIE ---

  Widget _buildField(TextEditingController controller, String label, IconData icon, 
      {TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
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
        // Effacer les erreurs quand l'utilisateur tape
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
        if (label.contains("Patente") && _numeroPatenteError != null) {
          setState(() => _numeroPatenteError = null);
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
      
      // Spécialité avec erreur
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
      
      // Adresse cabinet avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_adresseCabinetController, "Adresse cabinet", Icons.location_on_outlined),
          if (_adresseCabinetError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _adresseCabinetError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Téléphone cabinet avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_telephoneCabinetController, "Téléphone cabinet", Icons.phone_android_rounded, keyboardType: TextInputType.phone),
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
      
      // Nom de la boutique avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_nomBoutiqueController, "Nom de la boutique", Icons.store_mall_directory_outlined),
          if (_nomBoutiqueError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _nomBoutiqueError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Type de magasin avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDropdown(
            "Type de magasin", 
            _typesMagasin, 
            _selectedTypeMagasin, 
            (val) {
              setState(() => _selectedTypeMagasin = val);
              if (_typeMagasinError != null) setState(() => _typeMagasinError = null);
            }
          ),
          if (_typeMagasinError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12), // CORRIGÉ
              child: Text(
                _typeMagasinError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Numéro de patente avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_numeroPatenteController, "N° Patente", Icons.badge_outlined),
          if (_numeroPatenteError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _numeroPatenteError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Adresse magasin avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_adresseMagasinController, "Adresse magasin", Icons.map_outlined),
          if (_adresseMagasinError != null)
            Padding(
              padding: const EdgeInsets.only(top: 5, left: 12),
              child: Text(
                _adresseMagasinError!,
                style: GoogleFonts.poppins(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      
      const SizedBox(height: 15),
      
      // Téléphone magasin avec erreur
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(_telephoneMagasinController, "Téléphone magasin", Icons.phone_android_rounded, keyboardType: TextInputType.phone),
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
    // Validation des champs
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
          success = await auth.inscrireMagasin(
            nomresponsable: _nomController.text.trim(), 
            prenomresponsable: _prenomController.text.trim(), 
            email: _emailController.text.trim(), 
            motDePasse: _passwordController.text.trim(), 
            nomBoutique: _nomBoutiqueController.text.trim(), 
            typeMagasin: _selectedTypeMagasin!, 
            numeroPatente: _numeroPatenteController.text.trim(), 
            adresseMagasin: _adresseMagasinController.text.trim(), 
            telephoneMagasin: _telephoneMagasinController.text.trim()
          );
          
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
          // Nettoyer le message d'erreur
          if (errorMessage.startsWith('Exception: ')) {
            errorMessage = errorMessage.substring(11);
          }
          
          // Analyser le message d'erreur
          if (errorMessage.contains("Format de patente")) {
            setState(() {
              _numeroPatenteError = "Format de patente invalide";
            });
          } else if (errorMessage.contains("Email déjà utilisé")) {
            setState(() {
              _emailError = "Cet email est déjà utilisé";
            });
          } else if (errorMessage.contains("patente est déjà enregistré")) {
            setState(() {
              _numeroPatenteError = "Ce numéro de patente existe déjà";
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
      }

      if (!success && mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erreur d'inscription"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur de connexion: $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}