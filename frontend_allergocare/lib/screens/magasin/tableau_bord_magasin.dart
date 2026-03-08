import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../respensives/responsive.dart';
import '../../services/magasin_service.dart';
import '../../services/auth_service.dart';
import 'ajouter_produit_screen.dart';
import 'profil_magasin_screen.dart';
import 'liste_produits_screen.dart';
import '../../widgets/stats_card.dart';

class TableauBordMagasin extends StatefulWidget {
  final String email;
  final String magasinId;
  final String nomMagasin;
  final String? initialLogoUrl; // AJOUTÉ : paramètre optionnel pour le logo initial
  
  const TableauBordMagasin({
    super.key, 
    required this.email,
    required this.magasinId,
    required this.nomMagasin,
    this.initialLogoUrl, // AJOUTÉ
  });

  @override
  State<TableauBordMagasin> createState() => _TableauBordMagasinState();
}

class _TableauBordMagasinState extends State<TableauBordMagasin> {
  int _selectedIndex = 0;
  final MagasinService _magasinService = MagasinService();
  final AuthService _authService = AuthService();
  
  Map<String, dynamic>? _stats;
  List<dynamic>? _produitsRecents;
  bool _isLoading = true;
  String? _logoUrl; // Pour stocker l'URL du logo

  @override
  void initState() {
    super.initState();
    _logoUrl = widget.initialLogoUrl; // Utiliser le logo initial passé en paramètre
    _chargerDonnees();
    // Ne charger le logo que s'il n'y a pas d'initialLogoUrl
    if (widget.initialLogoUrl == null) {
      _chargerLogo();
    }
  }

  Future<void> _chargerDonnees() async {
    setState(() => _isLoading = true);
    
    final statsData = await _magasinService.getStatsMagasin(widget.magasinId);
    final produits = await _magasinService.getProduitsMagasin(widget.magasinId);
    
    if (mounted) {
      setState(() {
        _stats = statsData?['stats'];
        _produitsRecents = produits.take(3).toList();
        _isLoading = false;
      });
    }
  }

  Future<void> _chargerLogo() async {
    final magasin = await _magasinService.getProfilMagasin(widget.magasinId);
    if (mounted && magasin != null) {
      setState(() {
        _logoUrl = magasin.logoUrl;
      });
    }
  }

  Future<void> _deconnexion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Déconnexion",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Êtes-vous sûr de vouloir vous déconnecter ?",
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Annuler",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBD85C),
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              "Déconnexion",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    
    if (index == 1) {
      _showAlerteSnackbar();
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfilMagasinScreen(
            email: widget.email,
            magasinId: widget.magasinId,
          ),
        ),
      ).then((logoModifie) {
        if (logoModifie == true) {
          // Recharger le logo si modifié
          _chargerLogo();
        }
        if (mounted) {
          setState(() {
            _selectedIndex = 0;
          });
        }
      });
    }
  }

  void _showAlerteSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                "Page Alertes en cours de développement",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF50A5D5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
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
        : _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildAccueil();
      case 1:
        return _buildAlertes();
      case 2:
        return _buildProfilPlaceholder();
      default:
        return _buildAccueil();
    }
  }

  Widget _buildAccueil() {
    final isMobile = Responsive.isMobile(context);
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // HEADER AVEC LOGO
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              isMobile ? 15 : 20, 
              isMobile ? 10 : 15, 
              isMobile ? 15 : 20, 
              isMobile ? 15 : 18
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4CAF86), Color(0xFF50A5D5)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Barre de navigation supérieure
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Bouton retour
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: isMobile ? 16 : 18,
                        ),
                      ),
                    ),
                    
                    // Logo et titre
                    Row(
                      children: [
                        // Logo du magasin dans le header
                        if (_logoUrl != null && _logoUrl!.isNotEmpty)
                          Container(
                            width: 30,
                            height: 30,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: ClipOval(
                              child: Image.network(
                                _logoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Text(
                                      widget.nomMagasin.isNotEmpty 
                                        ? widget.nomMagasin[0].toUpperCase()
                                        : "M",
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF4CAF86),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        
                        Text(
                          "AllergoCare",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: Responsive.fontSize(
                              context: context,
                              mobile: 16,
                              tablet: 18,
                              desktop: 20,
                            ),
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    
                    // Bouton déconnexion
                    GestureDetector(
                      onTap: _deconnexion,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.logout_rounded,
                          color: Colors.white,
                          size: isMobile ? 16 : 18,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Message de bienvenue
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Bienvenue !",
                          style: GoogleFonts.poppins(
                            color: Colors.white70, 
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.nomMagasin,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: Responsive.fontSize(
                              context: context,
                              mobile: 18,
                              tablet: 20,
                              desktop: 22,
                            ),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Contenu principal (le reste inchangé)
          Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: Responsive.maxWidth(context)),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Cartes de statistiques
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: "PRODUITS ACTIFS",
                          value: "${_stats?['produitsActifs'] ?? 0}",
                          change: "+${_stats?['produitsCetteSemaine'] ?? 0} cette semaine",
                          icon: Icons.inventory_2_outlined,
                          color: const Color(0xFF4CAF86),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: StatsCard(
                          title: "ÉCONOMIES COMMUNAUTÉ",
                          value: "${_stats?['economieCommunaute'] ?? '1.2k'}",
                          change: "${_stats?['croissance'] ?? 0}% croissance",
                          icon: Icons.people_outline_rounded,
                          color: const Color(0xFF50A5D5),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Bouton Ajouter un produit
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AjouterProduitScreen(
                              magasinId: widget.magasinId,
                            )
                          ),
                        ).then((_) => _chargerDonnees());
                      },
                      icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                      label: Text(
                        " Ajouter un nouveau produit",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF86),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Section Portée Communautaire
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Portée Communautaire",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF50A5D5),
                        ),
                        child: Text(
                          "Voir Tout",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Avis récent
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                      border: Border.all(color: Colors.grey[100]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: const Color(0xFF50A5D5).withOpacity(0.1),
                              child: Text(
                                "S",
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF50A5D5),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Nouvel Avis",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: const Color(0xFF50A5D5),
                                    ),
                                  ),
                                  Text(
                                    "Il y a 2 minutes",
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: List.generate(5, (index) {
                                return const Icon(
                                  Icons.star,
                                  color: Color(0xFFFFC107),
                                  size: 16,
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '"Enfin trouvé un magasin local qui propose des granolas sans noix !..."',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[800],
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Produits récents
                  if (_produitsRecents != null && _produitsRecents!.isNotEmpty)
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Produits récents",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ListeProduitsScreen(
                                      magasinId: widget.magasinId,
                                    ),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF50A5D5),
                              ),
                              child: Text(
                                "Voir tout",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _produitsRecents!.length,
                          itemBuilder: (context, index) {
                            final produit = _produitsRecents![index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.grey[100]!),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(12),
                                      image: produit['photoUrl'] != null 
                                        ? DecorationImage(
                                            image: NetworkImage(produit['photoUrl']!),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                    ),
                                    child: produit['photoUrl'] == null 
                                      ? const Icon(Icons.image_outlined, color: Colors.grey, size: 30)
                                      : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          produit['nom'] ?? '',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _formaterDate(DateTime.parse(produit['dateAjout'])),
                                          style: GoogleFonts.poppins(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertes() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 20),
            Text(
              "Aucune alerte pour le moment",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Les notifications importantes apparaîtront ici",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFF4CAF86)),
            const SizedBox(height: 20),
            Text(
              "Redirection vers le profil...",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formaterDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Ajouté aujourd'hui";
    } else if (difference.inDays == 1) {
      return "Ajouté hier";
    } else {
      return "Ajouté il y a ${difference.inDays} jours";
    }
  }

  Widget _buildBottomNavigationBar() {
    final isMobile = Responsive.isMobile(context);
    
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF4CAF86),
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: isMobile ? 10 : 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: isMobile ? 10 : 11,
          ),
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 0 
                    ? const Color(0xFF4CAF86).withOpacity(0.1) 
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.home_rounded, size: 22),
              ),
              label: "ACCUEIL",
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 1 
                    ? const Color(0xFF4CAF86).withOpacity(0.1) 
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_none_rounded, size: 22),
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              label: "ALERTES",
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _selectedIndex == 2 
                    ? const Color(0xFF4CAF86).withOpacity(0.1) 
                    : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.person_outline_rounded, size: 22),
              ),
              label: "PROFIL",
            ),
          ],
        ),
      ),
    );
  }
}