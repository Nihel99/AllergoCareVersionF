const multer = require('multer');
const path = require('path');
const fs = require('fs');

// Créer les dossiers nécessaires
const dirs = [
    './images/produits',
    './uploads/cartes_fiscales',
    './images/logos',
    './images/profils',
    './images/publications' // ✅ AJOUT : dossier pour les publications
];

dirs.forEach(dir => {
    if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
        console.log(`📁 Dossier créé: ${dir}`);
    }
});

// Configuration pour les photos de produits
const storageProduits = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'images/produits/');
    },
    filename: function (req, file, cb) {
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        cb(null, 'produit-' + uniqueSuffix + path.extname(file.originalname));
    }
});

// Configuration pour les cartes fiscales
const storageCartesFiscales = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/cartes_fiscales/');
    },
    filename: function (req, file, cb) {
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        cb(null, 'carte-fiscale-' + uniqueSuffix + path.extname(file.originalname));
    }
});

// Configuration pour les logos des magasins
const storageLogos = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'images/logos/');
    },
    filename: function (req, file, cb) {
        const { magasinId } = req.params;
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        cb(null, `logo-${magasinId || 'magasin'}-${uniqueSuffix}${path.extname(file.originalname)}`);
    }
});

// ✅ Configuration pour les photos de profil des médecins
const storagePhotosProfil = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'images/profils/');
    },
    filename: function (req, file, cb) {
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        const email = req.params.email ? req.params.email.replace(/[@.]/g, '_') : 'medecin';
        cb(null, `profil-${email}-${uniqueSuffix}${path.extname(file.originalname)}`);
    }
});

// ✅ Configuration pour les publications
const storagePublications = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'images/publications/');
    },
    filename: function (req, file, cb) {
        const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
        cb(null, 'publication-' + uniqueSuffix + path.extname(file.originalname));
    }
});

// Filtre pour les types de fichiers autorisés
const fileFilter = (req, file, cb) => {
    const allowedTypes = /jpeg|jpg|png|gif|webp/;
    const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = allowedTypes.test(file.mimetype);

    if (mimetype && extname) {
        return cb(null, true);
    } else {
        cb(new Error('Format de fichier non autorisé (JPG, PNG, GIF, WEBP acceptés)'));
    }
};

// Créer les instances multer
const uploadProduit = multer({
    storage: storageProduits,
    limits: { fileSize: 5 * 1024 * 1024 }, // 5MB
    fileFilter: fileFilter
});

const uploadCarteFiscale = multer({
    storage: storageCartesFiscales,
    limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
    fileFilter: fileFilter
});

const uploadLogo = multer({
    storage: storageLogos,
    limits: { fileSize: 2 * 1024 * 1024 }, // 2MB
    fileFilter: fileFilter
});

// ✅ Instance pour les photos de profil
const uploadPhotoProfil = multer({
    storage: storagePhotosProfil,
    limits: { fileSize: 5 * 1024 * 1024 }, // 5MB
    fileFilter: fileFilter
});

// ✅ Instance pour les publications
const uploadPublication = multer({
    storage: storagePublications,
    limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
    fileFilter: fileFilter
});

// Export des différentes configurations
module.exports = {
    uploadProduit,
    uploadCarteFiscale,
    uploadLogo,
    uploadPhotoProfil,
    uploadPublication // ✅ AJOUTÉ
};