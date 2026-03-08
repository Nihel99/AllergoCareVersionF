const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { uploadCarteFiscale } = require('../middleware/multer-config'); // Changé ici

// Routes d'inscription
router.post('/inscrire/personne-allergique', authController.inscrirePersonneAllergique);
router.post('/inscrire/medecin', authController.inscrireMedecin);
router.post('/inscrire/magasin', uploadCarteFiscale.single('photoCarteFiscale'), authController.inscrireMagasin);

// Route de connexion
router.post('/connexion', authController.connexion);

// Routes OTP
router.post('/verifier-otp', authController.verifierOTP);
router.post('/renvoyer-otp', authController.renvoyerOTP);

// Routes mot de passe oublié
router.post('/mot-de-passe-oublie', authController.motDePasseOublie);
router.post('/verifier-code-reinitialisation', authController.verifierCodeReinitialisation);
router.post('/reinitialiser-mot-de-passe', authController.reinitialiserMotDePasse);

module.exports = router;