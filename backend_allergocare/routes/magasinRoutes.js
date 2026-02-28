const express = require('express');
const router = express.Router();
const Magasin = require('../models/Magasin');

// Récupérer tous les magasins (pour l'annuaire)
router.get('/tous', async (req, res) => {
    try {
        const magasins = await Magasin.find({ estVerifie: true })
            .select('-motDePasse -codeOTP -expirationOTP');
        res.json(magasins);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

// Récupérer les magasins par type
router.get('/type/:type', async (req, res) => {
    try {
        const magasins = await Magasin.find({ 
            typeMagasin: req.params.type,
            estVerifie: true
        }).select('-motDePasse -codeOTP -expirationOTP');
        res.json(magasins);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;