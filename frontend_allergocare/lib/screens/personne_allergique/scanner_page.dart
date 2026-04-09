import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:frontend_allergocare/l10n/app_localizations.dart';
import '../../services/api_service.dart';
import '../../services/allergie_service.dart'; 
import '../../services/ocr_service.dart';      

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  Map<String, dynamic>? result;
  bool scanning = true;
  bool loading = false;
  bool _hasPermission = false;
  final ImagePicker _picker = ImagePicker();
  
  // Contrôleur pour détecter QR et Barcodes
  final MobileScannerController _scannerController = MobileScannerController(
    formats: [BarcodeFormat.all], 
  );

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.camera.request();
    setState(() {
      _hasPermission = status.isGranted;
    });
  }

  // --- LOGIQUE CODE-BARRES (Vérification Allergies via API) ---
  void handleScan(String code) async {
    if (loading) return;
    setState(() {
      scanning = false;
      loading = true;
    });

    try {
      // Appel à ApiService qui compare déjà avec AllergieService.getAllergies()
      final res = await ApiService.analyzeProduct(code);
      if (mounted) {
        setState(() {
          result = res;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          scanning = true;
        });
      }
    }
  }

  // --- LOGIQUE QR CODE (Affichage direct) ---
  void _handleQRCode(String data) {
    setState(() {
      scanning = false;
      result = {
        "name": "QR Code détecté",
        "status": "INFO",
        "content": data,
      };
    });
  }

  // --- LOGIQUE OCR (Analyse Photo Ingrédients) ---
  Future<void> _scanIngredientsWithOCR() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    setState(() => loading = true);

    try {
      // Récupère les allergies réelles (ex: ["lactose"])
      List<String> userAllergies = await AllergieService.getAllergies();
      List<String> detected = await OcrService.analyzeImage(image.path, userAllergies);

      if (mounted) {
        setState(() {
          result = {
            "name": "Analyse Photo",
            "status": detected.isNotEmpty ? "DANGER" : "SAFE",
            "detected": detected,
          };
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    
    if (!_hasPermission) {
      return Scaffold(
        appBar: AppBar(title: Text(t.scanner)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, size: 64, color: Colors.grey),
              Text(t.cameraPermissionRequired),
              ElevatedButton(onPressed: _checkPermission, child: Text(t.grantPermission)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t.scanProductCamera, style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF4CAF86),
      ),
      body: scanning
          ? MobileScanner(
              controller: _scannerController,
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  final String code = barcodes.first.rawValue!;
                  
                  // Si numérique pur (EAN), on analyse le produit
                  if (RegExp(r'^[0-9]+$').hasMatch(code)) {
                    handleScan(code);
                  } else {
                    // Sinon, on affiche le contenu du QR
                    _handleQRCode(code);
                  }
                }
              },
            )
          : _buildResultScreen(context),
    );
  }

  Widget _buildResultScreen(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (loading) return const Center(child: CircularProgressIndicator(color: Color(0xFF4CAF86)));
    
    bool isSafe = result?["status"] == "SAFE";
    bool isDanger = result?["status"] == "DANGER";
    bool isInfo = result?["status"] == "INFO";
    bool isUnknown = result?["status"] == "UNKNOWN";
    
    Color themeColor = isSafe ? Colors.green : (isInfo ? Colors.blue : (isUnknown ? Colors.orange : Colors.red));

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isInfo ? Icons.qr_code_2 : (isSafe ? Icons.check_circle : Icons.warning), 
              size: 100, 
              color: themeColor
            ),
            const SizedBox(height: 20),
            Text(
              result?["name"] ?? t.unknownProduct,
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            
            if (isInfo) ...[
              Text(t.qrCodeContent),
              const SizedBox(height: 5),
              SelectableText(result?["content"] ?? "", textAlign: TextAlign.center, style: const TextStyle(color: Colors.blue)),
            ] else if (isUnknown) ...[
              Text(t.productNotInDatabase, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _scanIngredientsWithOCR,
                icon: const Icon(Icons.camera_alt),
                label: Text(t.scanIngredients),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
              ),
            ] else ...[
              Text(
                isSafe ? t.safeProduct : "${t.dangerProduct}${result?["detected"].join(', ')} ⚠️",
                style: GoogleFonts.poppins(fontSize: 20, color: themeColor, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: 40),
            SizedBox(
              width: 200,
              child: OutlinedButton(
                onPressed: () => setState(() { scanning = true; result = null; }),
                child: Text(t.scanAgain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}