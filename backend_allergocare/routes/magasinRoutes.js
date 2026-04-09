const express = require('express');
const router = express.Router();
const magasinController = require('../controllers/magasinController');
const { uploadProduit, uploadLogo } = require('../middleware/multer-config');
const authMiddleware = require('../middleware/authMiddleware');

// Toutes les routes nécessitent une authentification
router.use(authMiddleware);

// Routes produits
router.post('/produits/ajouter', uploadProduit.single('photo'), magasinController.ajouterProduit);
router.get('/produits', magasinController.getTousLesProduits);
router.get('/produits/:magasinId', magasinController.getProduitsMagasin);
router.get('/produit/:produitId', magasinController.getProduitById);
router.put('/produits/:produitId', uploadProduit.single('photo'), magasinController.modifierProduit);
router.delete('/produits/:produitId/:magasinId', magasinController.supprimerProduit);

// Routes statistiques et profil
router.get('/stats/:magasinId', magasinController.getStatsMagasin);
router.get('/profil/:magasinId', magasinController.getProfilMagasin);
router.put('/profil/:magasinId', magasinController.mettreAJourProfil);

// Routes logo
router.post('/logo/:magasinId', uploadLogo.single('logo'), magasinController.uploadLogo);
router.delete('/logo/:magasinId', magasinController.deleteLogo);

// Routes commentaires magasin
router.get('/produits/:produitId/commentaires', magasinController.getCommentairesProduit);
router.post('/produits/:produitId/commentaires', magasinController.ajouterCommentaireProduit);
router.put('/produits/:produitId/commentaires/:commentaireId', magasinController.modifierCommentaireProduit);
router.delete('/produits/:produitId/commentaires/:commentaireId', magasinController.supprimerCommentaireProduit);
router.post('/produits/:produitId/commentaires/repondre', magasinController.ajouterReponseCommentaireProduit);
router.put('/produits/:produitId/commentaires/:commentaireId/reponse', magasinController.modifierReponseCommentaireProduit);
router.delete('/produits/:produitId/commentaires/:commentaireId/reponse', magasinController.supprimerReponseCommentaireProduit);
router.get('/produits/:produitId/commentaires/count', magasinController.compterCommentairesProduit);

// Route commandes magasin
router.post('/commandes/ajouter', magasinController.creerCommande);
router.get('/commandes', magasinController.getCommandesMagasin);

// Routes likes produits
router.post('/produits/:produitId/like', magasinController.ajouterLikeProduit);

// Routes notifications magasin
router.get('/notifications', magasinController.getNotificationsMagasin);
router.put('/notifications/:notificationId/lue', magasinController.marquerNotificationLue);
router.get('/notifications/count', magasinController.compterNotificationsNonLues);

module.exports = router;