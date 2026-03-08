const express = require('express');
const router = express.Router();
const postController = require('../controllers/post.controller');
const { uploadProduit } = require('../middleware/multer-config');

// Routes Conseils
router.post('/conseils/publier', uploadProduit.single('image'), postController.publierConseil);
router.get('/conseils/tous', postController.getTousLesConseils);
router.get('/conseils/auteur/:email', postController.getConseilsParAuteur);

// Routes Recettes
router.post('/recettes/publier', uploadProduit.single('image'), postController.publierRecette);
router.get('/recettes/auteur/:email', postController.getRecettesParAuteur);

module.exports = router;