const express = require('express');
const router = express.Router();
const personneAllergiqueController = require('../controllers/personneAllergiqueController');
const magasinController = require('../controllers/magasinController');

// Routes pour les favoris
router.get('/favoris/:email', personneAllergiqueController.getFavoris);
router.post('/favoris', personneAllergiqueController.ajouterFavoris);

// Routes pour les enregistrements
router.get('/enregistrements/:email', personneAllergiqueController.getEnregistrements);
router.post('/enregistrements', personneAllergiqueController.ajouterEnregistrement);

// Routes pour l'historique
router.get('/historique/:email', personneAllergiqueController.getHistorique);
router.post('/historique', personneAllergiqueController.ajouterHistorique);

// Routes pour le panier
router.get('/panier/:email', personneAllergiqueController.getPanier);
router.post('/panier', personneAllergiqueController.ajouterAuPanier);

// Routes pour les commandes
router.post('/commandes', personneAllergiqueController.creerCommande);

// Routes pour les notifications
router.get('/notifications/:email', personneAllergiqueController.getNotifications);
router.post('/notifications/lire', personneAllergiqueController.marquerNotificationCommeLue);

// Routes pour les commentaires sur les produits
router.get('/produits/:produitId/commentaires', magasinController.getCommentairesProduit);
router.post('/produits/:produitId/commentaires', magasinController.ajouterCommentaireProduit);
router.put('/produits/:produitId/commentaires/:commentaireId', personneAllergiqueController.modifierCommentaireProduit);
router.delete('/produits/:produitId/commentaires/:commentaireId', personneAllergiqueController.supprimerCommentaireProduit);
router.post('/produits/:produitId/commentaires/:commentaireId/repondre', personneAllergiqueController.repondreCommentaireUtilisateur);
router.put('/produits/:produitId/commentaires/:commentaireId/reponse-utilisateur', personneAllergiqueController.modifierReponseUtilisateurCommentaire);
router.delete('/produits/:produitId/commentaires/:commentaireId/reponse-utilisateur', personneAllergiqueController.supprimerReponseUtilisateurCommentaire);

module.exports = router;