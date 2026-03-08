const Produit = require('../models/Produit');
const Magasin = require('../models/Magasin');
const mongoose = require('mongoose');
const fs = require('fs');
const path = require('path');

// Ajouter un produit
exports.ajouterProduit = async (req, res) => {
    try {
        const { nom, description, prix, categories, magasinId } = req.body;
        
        if (!prix || prix < 0) {
            return res.status(400).json({
                success: false,
                message: "Le prix est obligatoire et doit être positif"
            });
        }

        let photoUrl = null;
        if (req.file) {
            photoUrl = `/images/produits/${req.file.filename}`;
        }

        // Parser les catégories si elles sont envoyées en string JSON
        let categoriesArray = [];
        try {
            categoriesArray = typeof categories === 'string' ? JSON.parse(categories) : categories;
        } catch (e) {
            categoriesArray = categories || [];
        }

        const nouveauProduit = new Produit({
            nom,
            description,
            prix: parseFloat(prix),
            categories: categoriesArray,
            photoUrl,
            magasinId
        });

        await nouveauProduit.save();

        const produitsActifs = await Produit.countDocuments({ 
            magasinId: magasinId, 
            estActif: true 
        });

        await Magasin.findByIdAndUpdate(magasinId, {
            produitsActifs: produitsActifs
        });

        res.status(201).json({ 
            success: true, 
            message: "Produit ajouté avec succès !",
            produit: nouveauProduit
        });
    } catch (error) {
        console.error("Erreur ajout produit:", error);
        res.status(500).json({ 
            success: false, 
            message: "Erreur lors de l'ajout du produit"
        });
    }
};

// Récupérer les produits d'un magasin
exports.getProduitsMagasin = async (req, res) => {
    try {
        const { magasinId } = req.params;
        
        const produits = await Produit.find({ 
            magasinId: magasinId,
            estActif: true 
        }).sort({ dateAjout: -1 });

        res.status(200).json({
            success: true,
            produits
        });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};

// Supprimer un produit
exports.supprimerProduit = async (req, res) => {
    try {
        const { produitId, magasinId } = req.params;
        
        // Récupérer le produit pour obtenir l'URL de la photo
        const produit = await Produit.findById(produitId);
        
        if (produit && produit.photoUrl) {
            // Supprimer le fichier physique
            const filePath = path.join(__dirname, '..', produit.photoUrl);
            if (fs.existsSync(filePath)) {
                fs.unlinkSync(filePath);
                console.log("Photo produit supprimée:", filePath);
            }
        }
        
        await Produit.findByIdAndDelete(produitId);
        
        const produitsActifs = await Produit.countDocuments({ 
            magasinId: magasinId, 
            estActif: true 
        });

        await Magasin.findByIdAndUpdate(magasinId, {
            produitsActifs: produitsActifs
        });

        res.status(200).json({
            success: true,
            message: "Produit supprimé"
        });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};

// Récupérer les statistiques du magasin
exports.getStatsMagasin = async (req, res) => {
    try {
        const { magasinId } = req.params;
        
        const produitsActifs = await Produit.countDocuments({ 
            magasinId: magasinId, 
            estActif: true 
        });
        
        const produitsCetteSemaine = await Produit.countDocuments({
            magasinId: magasinId,
            dateAjout: { $gte: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000) }
        });

        const magasin = await Magasin.findById(magasinId);

        res.status(200).json({
            success: true,
            stats: {
                produitsActifs,
                produitsCetteSemaine,
                economieCommunaute: "1.2k",
                croissance: 8,
                nomMagasin: magasin?.nomMagasin || "Mon Magasin"
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};

// Récupérer le profil du magasin
exports.getProfilMagasin = async (req, res) => {
    try {
        const { magasinId } = req.params;
        
        const magasin = await Magasin.findById(magasinId)
            .select('-motDePasse -codeOTP -expirationOTP');

        if (!magasin) {
            return res.status(404).json({
                success: false,
                message: "Magasin non trouvé"
            });
        }

        res.status(200).json({
            success: true,
            magasin
        });
    } catch (error) {
        console.error("Erreur getProfilMagasin:", error);
        res.status(500).json({ success: false, error: error.message });
    }
};

// Mettre à jour le profil
exports.mettreAJourProfil = async (req, res) => {
    try {
        const { magasinId } = req.params;
        const updates = req.body;
        
        // Supprimer les champs non modifiables
        delete updates.motDePasse;
        delete updates._id;
        delete updates.photoCarteFiscale;
        delete updates.dateInscription;
        delete updates.dateAcceptation;
        delete updates.statut;
        delete updates.estVerifie;
        delete updates.estAccepte;
        delete updates.produitsActifs;
        delete updates.createdAt;
        delete updates.updatedAt;
        delete updates.logoUrl; // Ne pas modifier le logo via cette route

        const magasin = await Magasin.findByIdAndUpdate(
            magasinId,
            { $set: updates },
            { new: true, runValidators: true }
        ).select('-motDePasse -codeOTP -expirationOTP');

        if (!magasin) {
            return res.status(404).json({
                success: false,
                message: "Magasin non trouvé"
            });
        }

        res.status(200).json({
            success: true,
            message: "Profil mis à jour avec succès",
            magasin
        });
    } catch (error) {
        console.error("Erreur mise à jour profil:", error);
        res.status(500).json({ success: false, error: error.message });
    }
};

// Upload du logo
exports.uploadLogo = async (req, res) => {
    try {
        const { magasinId } = req.params;
        
        if (!req.file) {
            return res.status(400).json({
                success: false,
                message: "Aucun fichier fourni"
            });
        }

        const logoUrl = `/images/logos/${req.file.filename}`;
        
        // Récupérer le magasin pour obtenir l'ancien logo
        const magasin = await Magasin.findById(magasinId);
        
        if (!magasin) {
            // Supprimer le fichier uploadé si le magasin n'existe pas
            const filePath = path.join(__dirname, '..', logoUrl);
            if (fs.existsSync(filePath)) {
                fs.unlinkSync(filePath);
            }
            return res.status(404).json({
                success: false,
                message: "Magasin non trouvé"
            });
        }

        // Supprimer l'ancien logo s'il existe
        if (magasin.logoUrl) {
            const oldLogoPath = path.join(__dirname, '..', magasin.logoUrl);
            if (fs.existsSync(oldLogoPath)) {
                fs.unlinkSync(oldLogoPath);
                console.log("Ancien logo supprimé:", oldLogoPath);
            }
        }

        // Mettre à jour le magasin avec le nouveau logo
        const magasinMisAJour = await Magasin.findByIdAndUpdate(
            magasinId,
            { logoUrl: logoUrl },
            { new: true }
        ).select('-motDePasse -codeOTP -expirationOTP');

        res.status(200).json({
            success: true,
            message: "Logo uploadé avec succès",
            magasin: magasinMisAJour
        });
    } catch (error) {
        console.error("Erreur upload logo:", error);
        
        // En cas d'erreur, supprimer le fichier uploadé
        if (req.file) {
            const filePath = path.join(__dirname, '..', 'images/logos', req.file.filename);
            if (fs.existsSync(filePath)) {
                fs.unlinkSync(filePath);
            }
        }
        
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'upload du logo"
        });
    }
};

// Supprimer le logo
exports.deleteLogo = async (req, res) => {
    try {
        const { magasinId } = req.params;
        
        const magasin = await Magasin.findById(magasinId);
        
        if (!magasin) {
            return res.status(404).json({
                success: false,
                message: "Magasin non trouvé"
            });
        }

        // Supprimer le fichier physique
        if (magasin.logoUrl) {
            const logoPath = path.join(__dirname, '..', magasin.logoUrl);
            if (fs.existsSync(logoPath)) {
                fs.unlinkSync(logoPath);
                console.log("Logo supprimé:", logoPath);
            }
        }

        // Mettre à jour le magasin
        const magasinMisAJour = await Magasin.findByIdAndUpdate(
            magasinId,
            { logoUrl: null },
            { new: true }
        ).select('-motDePasse -codeOTP -expirationOTP');

        res.status(200).json({
            success: true,
            message: "Logo supprimé avec succès",
            magasin: magasinMisAJour
        });
    } catch (error) {
        console.error("Erreur suppression logo:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la suppression du logo"
        });
    }
};