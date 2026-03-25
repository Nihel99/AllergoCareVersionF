const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const authMiddleware = require('../middleware/authMiddleware');

// Routes PUBLIQUES
router.post('/connexion', adminController.connexionAdmin);
router.post('/mot-de-passe-oublie', adminController.motDePasseOublieAdmin);
router.post('/verifier-code', adminController.verifierCodeAdmin);
router.post('/reinitialiser-mot-de-passe', adminController.reinitialiserMotDePasseAdmin);

// Routes PROTÉGÉES (nécessitent authentification)
router.use(authMiddleware);

router.get('/utilisateurs', adminController.getUtilisateurs);
router.put('/accepter-utilisateur', adminController.accepterUtilisateur);
router.put('/rejeter-utilisateur', adminController.rejeterUtilisateur);
router.get('/profil', adminController.getProfilAdmin);
router.put('/profil', adminController.updateProfilAdmin);

module.exports = router;