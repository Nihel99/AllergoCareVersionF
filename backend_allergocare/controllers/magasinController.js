const Produit = require('../models/Produit');
const Magasin = require('../models/Magasin');
const Commentaire = require('../models/Commentaire');
const mongoose = require('mongoose');
const fs = require('fs');
const path = require('path');

// ==================== GESTION DES PRODUITS ====================

// Ajouter un produit
exports.ajouterProduit = async (req, res) => {
    try {
        const { nom, description, prix, categories, magasinId, ingredients } = req.body;
        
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

        let categoriesArray = [];
        try {
            categoriesArray = typeof categories === 'string' ? JSON.parse(categories) : categories;
        } catch (e) {
            categoriesArray = categories || [];
        }

        let ingredientsArray = [];
        try {
            ingredientsArray = typeof ingredients === 'string' ? JSON.parse(ingredients) : ingredients;
        } catch (e) {
            ingredientsArray = ingredients || [];
        }

        const nouveauProduit = new Produit({
            nom,
            description,
            prix: parseFloat(prix),
            categories: categoriesArray,
            ingredients: ingredientsArray,
            photoUrl,
            magasinId,
            likes: 0,
            commentaires: 0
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
        console.error("❌ Erreur ajout produit:", error);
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

// Récupérer un produit par ID
exports.getProduitById = async (req, res) => {
    try {
        const { produitId } = req.params;
        
        const produit = await Produit.findById(produitId);

        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
            });
        }

        res.status(200).json({
            success: true,
            produit
        });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
};

// Modifier un produit
exports.modifierProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        const { nom, description, prix, categories, magasinId, estActif, ingredients } = req.body;
        
        const produit = await Produit.findById(produitId);
        
        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
            });
        }

        let categoriesArray = categories;
        if (typeof categories === 'string') {
            try {
                categoriesArray = JSON.parse(categories);
            } catch (e) {
                categoriesArray = categories.split(',').map(c => c.trim());
            }
        }

        let ingredientsArray = ingredients;
        if (typeof ingredients === 'string') {
            try {
                ingredientsArray = JSON.parse(ingredients);
            } catch (e) {
                ingredientsArray = ingredients.split(',').map(i => i.trim());
            }
        }

        const updates = {
            nom: nom || produit.nom,
            description: description || produit.description,
            prix: prix ? parseFloat(prix) : produit.prix,
            categories: categoriesArray || produit.categories,
            ingredients: ingredientsArray || produit.ingredients || []
        };

        if (estActif !== undefined) {
            updates.estActif = estActif === 'true' || estActif === true;
        }

        if (req.file) {
            if (produit.photoUrl) {
                const oldPhotoPath = path.join(__dirname, '..', produit.photoUrl);
                if (fs.existsSync(oldPhotoPath)) {
                    fs.unlinkSync(oldPhotoPath);
                }
            }
            updates.photoUrl = `/images/produits/${req.file.filename}`;
        }

        const produitModifie = await Produit.findByIdAndUpdate(
            produitId,
            { $set: updates },
            { new: true, runValidators: true }
        );

        const produitsActifs = await Produit.countDocuments({ 
            magasinId: magasinId || produit.magasinId, 
            estActif: true 
        });

        await Magasin.findByIdAndUpdate(magasinId || produit.magasinId, {
            produitsActifs: produitsActifs
        });

        res.status(200).json({
            success: true,
            message: "Produit modifié avec succès",
            produit: produitModifie
        });

    } catch (error) {
        console.error("❌ Erreur modification produit:", error);
        res.status(500).json({ 
            success: false, 
            message: "Erreur lors de la modification du produit: " + error.message 
        });
    }
};

// Supprimer un produit
exports.supprimerProduit = async (req, res) => {
    try {
        const { produitId, magasinId } = req.params;
        
        const produit = await Produit.findById(produitId);
        
        // Supprimer les commentaires associés au produit
        await Commentaire.deleteMany({ 
            referenceType: 'produit', 
            referenceId: produitId 
        });
        
        if (produit && produit.photoUrl) {
            const filePath = path.join(__dirname, '..', produit.photoUrl);
            if (fs.existsSync(filePath)) {
                fs.unlinkSync(filePath);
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
            message: "Produit supprimé avec succès"
        });
    } catch (error) {
        console.error("❌ Erreur suppression produit:", error);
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
        console.error("❌ Erreur stats:", error);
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
        console.error("❌ Erreur getProfilMagasin:", error);
        res.status(500).json({ success: false, error: error.message });
    }
};

// Mettre à jour le profil
exports.mettreAJourProfil = async (req, res) => {
    try {
        const { magasinId } = req.params;
        const updates = req.body;
        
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
        delete updates.logoUrl;

        if (updates.telephoneMagasin && !/^\d{8}$/.test(updates.telephoneMagasin)) {
            return res.status(400).json({
                success: false,
                message: "Le numéro de téléphone doit contenir exactement 8 chiffres"
            });
        }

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
        console.error("❌ Erreur mise à jour profil:", error);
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
        
        const magasin = await Magasin.findById(magasinId);
        
        if (!magasin) {
            const filePath = path.join(__dirname, '..', logoUrl);
            if (fs.existsSync(filePath)) {
                fs.unlinkSync(filePath);
            }
            return res.status(404).json({
                success: false,
                message: "Magasin non trouvé"
            });
        }

        if (magasin.logoUrl) {
            const oldLogoPath = path.join(__dirname, '..', magasin.logoUrl);
            if (fs.existsSync(oldLogoPath)) {
                fs.unlinkSync(oldLogoPath);
            }
        }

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
        console.error("❌ Erreur upload logo:", error);
        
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

        if (magasin.logoUrl) {
            const logoPath = path.join(__dirname, '..', magasin.logoUrl);
            if (fs.existsSync(logoPath)) {
                fs.unlinkSync(logoPath);
            }
        }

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
        console.error("❌ Erreur suppression logo:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la suppression du logo"
        });
    }
};

// ==================== GESTION DES COMMENTAIRES MAGASIN ====================

// Récupérer les commentaires d'un produit
exports.getCommentairesProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        
        const commentaires = await Commentaire.find({
            referenceType: 'produit',
            referenceId: produitId
        }).sort({ dateCreation: -1 });
        
        res.status(200).json({
            success: true,
            commentaires: commentaires
        });
    } catch (error) {
        console.error("❌ Erreur récupération commentaires:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la récupération des commentaires"
        });
    }
};

// Ajouter un commentaire à un produit
exports.ajouterCommentaireProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        const { message, utilisateurId, utilisateurNom } = req.body;
        
        if (!message || message.trim() === "") {
            return res.status(400).json({
                success: false,
                message: "Le message ne peut pas être vide"
            });
        }
        
        const nouveauCommentaire = new Commentaire({
            referenceType: 'produit',
            referenceId: produitId,
            utilisateurId: utilisateurId,
            utilisateurNom: utilisateurNom || "Utilisateur",
            message: message.trim(),
            dateCreation: new Date()
        });
        
        await nouveauCommentaire.save();
        
        // Mettre à jour le compteur de commentaires du produit
        const commentaireCount = await Commentaire.countDocuments({
            referenceType: 'produit',
            referenceId: produitId
        });
        await Produit.findByIdAndUpdate(produitId, {
            commentaires: commentaireCount
        });
        
        res.status(201).json({
            success: true,
            message: "Commentaire ajouté avec succès",
            commentaire: nouveauCommentaire
        });
    } catch (error) {
        console.error("❌ Erreur ajout commentaire:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout du commentaire"
        });
    }
};

// Ajouter une réponse du magasin
exports.ajouterReponseCommentaireProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        const { message, magasinId, commentaireId } = req.body;
        
        if (!message || message.trim() === "") {
            return res.status(400).json({
                success: false,
                message: "La réponse ne peut pas être vide"
            });
        }
        
        let commentaire;
        
        if (commentaireId) {
            commentaire = await Commentaire.findById(commentaireId);
            if (!commentaire) {
                return res.status(404).json({
                    success: false,
                    message: "Commentaire non trouvé"
                });
            }
            
            commentaire.reponse = message.trim();
            commentaire.dateReponse = new Date();
            await commentaire.save();
        } else {
            commentaire = new Commentaire({
                referenceType: 'produit',
                referenceId: produitId,
                utilisateurId: magasinId,
                utilisateurNom: "Magasin",
                message: message.trim(),
                dateCreation: new Date()
            });
            await commentaire.save();
        }
        
        res.status(200).json({
            success: true,
            message: "Réponse ajoutée avec succès",
            commentaire: commentaire
        });
    } catch (error) {
        console.error("❌ Erreur ajout réponse:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout de la réponse"
        });
    }
};

// Compter les commentaires d'un produit
exports.compterCommentairesProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        
        const count = await Commentaire.countDocuments({
            referenceType: 'produit',
            referenceId: produitId
        });
        
        res.status(200).json({
            success: true,
            count: count
        });
    } catch (error) {
        console.error("❌ Erreur comptage commentaires:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors du comptage des commentaires"
        });
    }
};

// Ajouter un like à un produit
exports.ajouterLikeProduit = async (req, res) => {
    try {
        const { produitId } = req.params;
        
        const produit = await Produit.findById(produitId);
        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
            });
        }
        
        produit.likes = (produit.likes || 0) + 1;
        await produit.save();
        
        res.status(200).json({
            success: true,
            message: "Like ajouté avec succès",
            likes: produit.likes
        });
    } catch (error) {
        console.error("❌ Erreur ajout like:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout du like"
        });
    }
};