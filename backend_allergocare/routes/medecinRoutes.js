const express = require('express');
const router = express.Router();
const medecinController = require('../controllers/medecin.controller');
const { uploadPhotoProfil } = require('../middleware/multer-config');
const authMiddleware = require('../middleware/authMiddleware');

// Toutes les routes nécessitent une authentification
router.use(authMiddleware);

// Récupérer profil médecin
router.get('/profil/:email', medecinController.getProfilMedecin);

// Mettre à jour téléphone et adresse
router.put('/profil/:email', medecinController.mettreAJourProfilMedecin);

// ✅ Upload photo de profil
router.post('/profil/:email/photo', 
    uploadPhotoProfil.single('photo'), 
    medecinController.uploadPhotoProfil
);
module.exports = router;