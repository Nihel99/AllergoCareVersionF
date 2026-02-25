const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');

// Inscription et Connexion
router.post('/register', authController.register);
router.post('/login', authController.login);

// Vérification OTP (Code à 6 chiffres)
router.post('/verify-otp', authController.verifyOTP); //

// Mot de passe oublié (Code à 8 caractères)
router.post('/forgot-password', authController.forgotPassword);

// --- LA LIGNE MANQUANTE POUR LES ALLERGIES ---
router.post('/update-allergies', authController.updateAllergies); //

module.exports = router;