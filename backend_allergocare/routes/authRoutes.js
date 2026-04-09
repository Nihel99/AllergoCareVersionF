// backend/routes/authRoutes.js
const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { uploadCarteFiscale } = require('../middleware/multer-config');

router.post('/inscription/personne', authController.inscrirePersonneAllergique);
router.post('/inscription/medecin', authController.inscrireMedecin);
router.post('/inscription/magasin', uploadCarteFiscale.single('photoCarteFiscale'), authController.inscrireMagasin);
router.post('/verifier-code', authController.verifierOTP);
router.post('/renvoyer-code', authController.renvoyerOTP);
router.post('/connexion', authController.connexion);
router.post('/mot-de-passe-oublie', authController.motDePasseOublie);
router.post('/reinitialiser-mot-de-passe', authController.reinitialiserMotDePasse);
router.post('/verifier-medecin-email', authController.verifierMedecinParEmail);
router.get('/profil-complet/:email', authController.getProfilComplet);
router.post('/mettre-jour-allergies', authController.mettreAJourAllergies);
router.get('/medecins-par-specialite/:specialite', authController.getMedecinsParSpecialite);

module.exports = router;