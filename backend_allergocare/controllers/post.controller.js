const Recette = require('../models/Recette');
const Conseil = require('../models/Conseil');

// --- PUBLIER UN CONSEIL ---
exports.publierConseil = async (req, res) => {
    try {
        console.log("📥 Données conseil reçues:", req.body);
        
        const conseilData = {
            titre: req.body.titre,
            contenu: req.body.contenu,
            auteurEmail: req.body.auteurEmail,
            imageUrl: req.file ? `/images/${req.file.filename}` : null
        };

        const nouveauConseil = new Conseil(conseilData);
        await nouveauConseil.save();

        res.status(201).json({ 
            succes: true, 
            conseil: nouveauConseil 
        });
    } catch (e) {
        console.error("❌ Erreur publication conseil:", e);
        res.status(500).json({ 
            succes: false, 
            error: e.message 
        });
    }
};

// --- GET TOUS LES CONSEILS ---
exports.getTousLesConseils = async (req, res) => {
    try {
        const conseils = await Conseil.find().sort({ createdAt: -1 });
        res.status(200).json(conseils);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
};

// --- GET CONSEILS PAR AUTEUR ---
exports.getConseilsParAuteur = async (req, res) => {
    try {
        const conseils = await Conseil.find({ auteurEmail: req.params.email }).sort({ createdAt: -1 });
        res.status(200).json(conseils);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
};

// --- PUBLIER RECETTE ---
exports.publierRecette = async (req, res) => {
    try {
        console.log("📥 Données recette reçues:", req.body);

        const recetteData = {
            titre: req.body.titre,
            auteurEmail: req.body.auteurEmail,
            ingredients: JSON.parse(req.body.ingredients || '[]'),
            etapes: JSON.parse(req.body.etapes || '[]'),
            imageUrl: req.file ? `/images/${req.file.filename}` : null
        };

        const nouvelleRecette = new Recette(recetteData);
        await nouvelleRecette.save();

        res.status(201).json({ 
            succes: true, 
            recette: nouvelleRecette 
        });
    } catch (e) {
        console.error("❌ Erreur publication recette:", e);
        res.status(500).json({ 
            succes: false, 
            error: e.message 
        });
    }
};

// --- GET RECETTES PAR AUTEUR ---
exports.getRecettesParAuteur = async (req, res) => {
    try {
        const recettes = await Recette.find({ auteurEmail: req.params.email }).sort({ createdAt: -1 });
        res.status(200).json(recettes);
    } catch (e) {
        res.status(500).json({ error: e.message });
    }
};