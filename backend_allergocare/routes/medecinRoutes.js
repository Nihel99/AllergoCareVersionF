const express = require('express');
const router = express.Router();
const Medecin = require('../models/Medecin');

// Récupérer tous les médecins (pour l'annuaire)
router.get('/tous', async (req, res) => {
    try {
        const medecins = await Medecin.find({ estVerifie: true })
            .select('-motDePasse -codeOTP -expirationOTP');
        res.json(medecins);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

// Récupérer les médecins par spécialité
router.get('/specialite/:specialite', async (req, res) => {
    try {
        const medecins = await Medecin.find({ 
            specialite: req.params.specialite,
            estVerifie: true
        }).select('-motDePasse -codeOTP -expirationOTP');
        res.json(medecins);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;