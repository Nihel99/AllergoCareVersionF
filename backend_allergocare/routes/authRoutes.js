// routes/authRoutes.js
const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const jwt = require('jsonwebtoken'); // Nécessaire pour la connexion admin

// Inscriptions séparées
router.post('/inscrire/personne-allergique', authController.inscrirePersonneAllergique);
router.post('/inscrire/medecin', authController.inscrireMedecin);
router.post('/inscrire/magasin', authController.inscrireMagasin);

// Connexion unique (Utilisateurs)
router.post('/connexion', authController.connexion);

// --- NOUVELLE ROUTE : Connexion Admin ---
router.post('/connexion-admin', (req, res) => {
    const { email, motDePasse } = req.body;
    
    // Vérification avec les identifiants du .env
    if (email === process.env.ADMIN_EMAIL && motDePasse === process.env.ADMIN_PASSWORD) {
        const token = jwt.sign(
            { id: 'admin', type: 'admin' }, 
            process.env.JWT_SECRET, 
            { expiresIn: '1h' }
        );
        return res.json({ token, type: 'admin', message: "Connexion réussie" });
    }
    
    res.status(401).json({ message: "Identifiants incorrects" });
});

// Vérification OTP
router.post('/verifier-otp', authController.verifierOTP);
router.post('/renvoyer-otp', authController.renvoyerOTP);

// Mot de passe oublié
router.post('/mot-de-passe-oublie', authController.motDePasseOublie);
router.post('/verifier-code-reinitialisation', authController.verifierCodeReinitialisation);
router.post('/reinitialiser-mot-de-passe', authController.reinitialiserMotDePasse);

// Allergies (pour personne allergique)
router.post('/mettre-jour-allergies', authController.mettreAJourAllergies);

module.exports = router;