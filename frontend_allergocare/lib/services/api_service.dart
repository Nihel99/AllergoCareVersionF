import 'dart:convert';
import 'package:http/http.dart' as http;
import 'allergie_service.dart';

class ApiService {
  static Future<Map<String, dynamic>> analyzeProduct(String barcode) async {
    final url = "https://world.openfoodfacts.org/api/v0/product/$barcode.json";

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data["status"] == 0 || data["product"] == null) {
        return {"name": "Produit inconnu", "status": "UNKNOWN", "detected": []};
      }

      final product = data["product"];
      final String name = product["product_name"] ?? "Produit sans nom";
      final List<dynamic> allergensTags = product["allergens_tags"] ?? [];
      final String ingredients = (product["ingredients_text"] ?? "").toLowerCase();

      // On récupère les allergies de l'utilisateur (ex: ["lactose"])
      List<String> userAllergies = await AllergieService.getAllergies();
      List<String> detected = [];

      // Dictionnaire étendu (Synonymes)
      const Map<String, List<String>> dictionary = {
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

      for (var allergy in userAllergies) {
        // On récupère les termes à chercher pour cette allergie
        List<String> termsToSearch = dictionary[allergy] ?? [allergy];

        bool isDangerous = false;
        for (var term in termsToSearch) {
          // 1. Vérification dans les tags officiels
          bool foundInTags = allergensTags.any((tag) => 
              tag.toString().toLowerCase().contains(term));
          
          // 2. Vérification dans le texte brut des ingrédients
          bool foundInIngredients = ingredients.contains(term);

          if (foundInTags || foundInIngredients) {
            isDangerous = true;
            break;
          }
        }

        if (isDangerous) {
          detected.add(allergy);
        }
      }

      return {
        "name": name,
        "status": detected.isNotEmpty ? "DANGER" : "SAFE",
        "detected": detected,
      };
    } catch (e) {
      return {"name": "Erreur réseau", "status": "UNKNOWN", "detected": []};
    }
  }
}