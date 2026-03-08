const express = require('express');
const router = express.Router();
const magasinController = require('../controllers/magasinController');
const { uploadProduit, uploadLogo } = require('../middleware/multer-config'); // Changé ici
const authMiddleware = require('../middleware/authMiddleware');

router.use(authMiddleware);

router.post('/produits/ajouter', uploadProduit.single('photo'), magasinController.ajouterProduit);
router.get('/produits/:magasinId', magasinController.getProduitsMagasin);
router.delete('/produits/:produitId/:magasinId', magasinController.supprimerProduit);
router.get('/stats/:magasinId', magasinController.getStatsMagasin);
router.get('/profil/:magasinId', magasinController.getProfilMagasin);
router.put('/profil/:magasinId', magasinController.mettreAJourProfil);
router.post('/logo/:magasinId', uploadLogo.single('logo'), magasinController.uploadLogo);
router.delete('/logo/:magasinId', magasinController.deleteLogo);

module.exports = router;