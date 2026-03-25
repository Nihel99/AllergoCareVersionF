const express = require('express');
const router = express.Router();
const postController = require('../controllers/postController');
const authMiddleware = require('../middleware/authMiddleware');
const { uploadPublication } = require('../middleware/multer-config');

// Appliquer l'authentification à toutes les routes
router.use(authMiddleware);

// Routes publications
router.post('/publier', uploadPublication.single('image'), postController.publierPublication);
router.get('/', postController.getToutesPublications);
router.get('/auteur/:email', postController.getPublicationsParAuteur);
router.put('/:id', uploadPublication.single('image'), postController.modifierPublication);
router.delete('/:id', postController.supprimerPublication);
router.post('/:publicationId/like', postController.ajouterLike);

// Routes commentaires
router.get('/:publicationId/commentaires', postController.getCommentairesPublication);
router.post('/:publicationId/commentaires', postController.ajouterCommentaire);
router.post('/commentaires/:commentaireId/reponse', postController.ajouterReponseCommentaire);

module.exports = router;