// routes/adminRoutes.js
const express = require('express');
const router = express.Router();
const Magasin = require('../models/Magasin');
const Medecin = require('../models/Medecin');
const PersonneAllergique = require('../models/PersonneAllergique');
const authAdmin = require('../middleware/authMiddleware');

// GET: Récupérer tous les utilisateurs
router.get('/utilisateurs', authAdmin, async (req, res) => {
    try {
        // Nous retirons le select pour récupérer TOUS les champs
        const magasins = await Magasin.find();
        const medecins = await Medecin.find();
        const personnes = await PersonneAllergique.find();
        
        res.json({
            magasins,
            medecins,
            personnes,
            total: magasins.length + medecins.length + personnes.length
        });
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

// PUT: Activer ou Supprimer (Rejeter) un utilisateur
router.put('/valider-utilisateur', authAdmin, async (req, res) => {
    const { id, type, action } = req.body; // action: 'activer' ou 'rejeter'
    try {
        let Model;
        if (type === 'magasin') Model = Magasin;
        else if (type === 'medecin') Model = Medecin;
        else if (type === 'personne') Model = PersonneAllergique;
        else return res.status(400).json({ message: "Type invalide" });
        
        if (action === 'activer') {
            await Model.findByIdAndUpdate(id, { estVerifie: true });
            res.json({ message: "Utilisateur activé" });
        } else if (action === 'rejeter') {
            // SUPPRESSION DE LA BASE DE DONNÉES
            await Model.findByIdAndDelete(id);
            res.json({ message: "Utilisateur supprimé" });
        }
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;