import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  static final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  static Future<List<String>> analyzeImage(String path, List<String> userAllergies) async {
    final inputImage = InputImage.fromFilePath(path);
    final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
    
    String extractedText = recognizedText.text.toLowerCase();

    // Dictionnaire bilingue (Français + Arabe) pour la Tunisie 🇹🇳
    Map<String, List<String>> dictionary = {
     "lactose":[

  // --- PRODUITS DIRECTS ---
  "lait","lait entier","lait écrémé","lait demi-écrémé",
  "milk","whole milk","skim milk","low fat milk",
  "حليب","حليب كامل","حليب منزوع الدسم",

  // --- PRODUITS LAITIERS ---
  "fromage","yaourt","crème","beurre","crème fraîche",
  "cheese","yogurt","cream","butter","sour cream",
  "جبن","زبادي","كريمة","زبدة",

  // --- DÉRIVÉS INDUSTRIELS (TRÈS IMPORTANT) ---
  "lactose","lactosérum","petit-lait","caséine","caséinate",
  "milk solids","milk powder","whey","whey protein",
  "casein","caseinate","milk protein",
  "لاكتوز",

  // --- ADDITIFS / FORMES CACHÉES ---
  "protéines de lait","protéine laitière","matière grasse laitière",
  "milk fat","milk derivative","milk extract",
  "dry milk","evaporated milk","condensed milk",
  "lait en poudre","lait concentré","lait évaporé",

  // --- AUTRES PRODUITS ---
  "ghee","glace","crème glacée","ice cream",
  "milkshake","milkshake powder",

  // --- PRODUITS TRANSFORMÉS CONTENANT DU LAIT ---
  "chocolat au lait","milk chocolate",
  "caramel au lait","custard","flan",
  "biscuit au lait","pain au lait",

  // --- TERMES TECHNIQUES (souvent cachés) ---
  "albumine de lait","lactalbumine","lactoglobuline",
  "lactoferrine","lactulose"
],
        "lait": ["milk", "lait", "lactose", "beurre", "crème", "fromage"],
       "oeufs": [

  // --- BASIQUE ---
  "oeuf","jaune d'oeuf","blanc d'oeuf",
  "egg","egg yolk","egg white",
  "بيض",

  // --- DÉRIVÉS ---
  "albumine","ovalbumine","ovotransferrine",
  "albumin","ovalbumin","ovomucoid",

  // --- PRODUITS ---
  "mayonnaise","meringue","pâtisserie",
  "mayonnaise","meringue","cake",

  // --- INDUSTRIEL ---
  "egg powder","dried egg","liquid egg"
],
"fruits à coque": [

  // --- TYPES ---
  "amande","noisette","noix","pistache","cajou",
  "almond","hazelnut","walnut","pistachio","cashew",
  "لوز","بندق","جوز","فستق",

  // --- AUTRES ---
  "noix de pécan","macadamia","brazil nut",

  // --- DÉRIVÉS ---
  "huile de noix","pâte d'amande",
  "nut oil","nut butter"
],
"soja": [

  // --- BASIQUE ---
  "soja","tofu","sauce soja",
  "soy","soya","soy sauce",
  "صويا","صلصة الصويا",

  // --- DÉRIVÉS ---
  "lécithine de soja","protéine de soja",
  "soy lecithin","soy protein",

  // --- CACHÉS ---
  "tvp","vegetable protein","hydrolyzed vegetable protein"
],
"poissons": [

  "poisson","thon","saumon",
  "fish","tuna","salmon",
  "سمك",

  // dérivés
  "huile de poisson","fish oil","omega 3"
],
"crustacés": [

  "crevette","crabe","homard",
  "shrimp","crab","lobster",
  "جمبري","سلطعون",

  // caché
  "shellfish"
],
"mollusques": [

  "moule","huître","calamar",
  "mussels","oyster","squid",
  "محار","حبار"
],
"sésame": [

  "sésame","tahini","huile de sésame",
  "sesame","sesame oil",
  "سمسم","جلجلان"
],
"moutarde": [
  "moutarde","mustard","خردل"
],
"céleri": [
  "céleri","celery","كرفس"
],
"lupin": [
  "lupin","farine de lupin","lupine","ترمس"
],
"sulfites": [
  "sulfite","dioxyde de soufre",
  "sulphite","so2",
  "e220","e221","e222","e223","e224","e228"
],

 "arachides": [

  // --- BASIQUE ---
  "arachide","cacahuète",
  "peanut","groundnut",
  "فول سوداني","كاوكاو",

  // --- DÉRIVÉS ---
  "huile d'arachide","beurre de cacahuète",
  "peanut oil","peanut butter",

  // --- CACHÉS ---
  "arachis oil","protein peanut"
],
        "gluten":[

  // --- CÉRÉALES ---
  "blé","orge","seigle","épeautre","kamut",
  "wheat","barley","rye","spelt",
  "قمح","شعير","سميد",

  // --- PRODUITS ---
  "farine","semoule","couscous","pain","pâtes",
  "flour","semolina","bread","pasta",
  "خبز","كسكسي","مقرونة",

  // --- DÉRIVÉS CACHÉS ---
  "gluten","amidon de blé","amidon modifié",
  "starch","modified starch","wheat starch",
  "malt","malt extract","maltodextrin",

  // --- INDUSTRIEL ---
  "protéine de blé","wheat protein",
  "son de blé","wheat bran"
],
    };

    List<String> detected = [];

    for (var allergy in userAllergies) {
      List<String> terms = dictionary[allergy] ?? [allergy];
      if (terms.any((term) => extractedText.contains(term))) {
        detected.add(allergy);
      }
    }

    return detected;
  }

  static void close() {
    _textRecognizer.close();
  }
}