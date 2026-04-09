const Produit = require('../models/Produit');
const Magasin = require('../models/Magasin');
const Commentaire = require('../models/Commentaire');
const mongoose = require('mongoose');
const fs = require('fs');
const path = require('path');

// Ajouter un produit (inchangé)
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

// Récupérer un produit par ID (pour modification)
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
        const { nom, description, prix, categories, estActif } = req.body;
        
        const produit = await Produit.findById(produitId);
        
        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
            });
        }

        // Préparer les mises à jour
        const updates = {
            nom,
            description,
            prix: parseFloat(prix),
            categories: typeof categories === 'string' ? JSON.parse(categories) : categories
        };

        // Si estActif est fourni, l'ajouter aux mises à jour
        if (estActif !== undefined) {
            updates.estActif = estActif;
        }

        // Gestion de la nouvelle photo
        if (req.file) {
            // Supprimer l'ancienne photo si elle existe
            if (produit.photoUrl) {
                const oldPhotoPath = path.join(__dirname, '..', produit.photoUrl);
                if (fs.existsSync(oldPhotoPath)) {
                    fs.unlinkSync(oldPhotoPath);
                }
            }
            updates.photoUrl = `/images/produits/${req.file.filename}`;
        }

        // Mettre à jour le produit
        const produitModifie = await Produit.findByIdAndUpdate(
            produitId,
            { $set: updates },
            { new: true, runValidators: true }
        );

        // Mettre à jour le compteur de produits actifs du magasin
        const produitsActifs = await Produit.countDocuments({ 
            magasinId: produit.magasinId, 
            estActif: true 
        });

        await Magasin.findByIdAndUpdate(produit.magasinId, {
            produitsActifs: produitsActifs
        });

        res.status(200).json({
            success: true,
            message: "Produit modifié avec succès",
            produit: produitModifie
        });
    } catch (error) {
        console.error("Erreur modification produit:", error);
        res.status(500).json({ 
            success: false, 
            message: "Erreur lors de la modification du produit"
        });
    }
};

// Supprimer un produit
exports.supprimerProduit = async (req, res) => {
    try {
        const { produitId, magasinId } = req.params;
        
        const produit = await Produit.findById(produitId);
        
        if (produit && produit.photoUrl) {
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

        // Validation du téléphone si présent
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
        console.error("Erreur upload logo:", error);
        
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
        console.error("Erreur suppression logo:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la suppression du logo"
        });
    }
};

// ==================== GESTION DES COMMENTAIRES SUR LES PRODUITS ====================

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
        console.error("❌ Erreur récupération commentaires produit:", error);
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

        // Vérifier que le produit existe
        const produit = await Produit.findById(produitId);
        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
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

        res.status(201).json({
            success: true,
            message: "Commentaire ajouté avec succès",
            commentaire: nouveauCommentaire
        });
    } catch (error) {
        console.error("❌ Erreur ajout commentaire produit:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout du commentaire"
        });
    }
};

// Ajouter une réponse à un commentaire sur un produit (par le magasin)
exports.repondreCommentaireProduit = async (req, res) => {
    try {
        const { commentaireId } = req.params;
        const { message, auteurNom, magasinId } = req.body;

        if (!message || message.trim() === "") {
            return res.status(400).json({
                success: false,
                message: "La réponse ne peut pas être vide"
            });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({
                success: false,
                message: "Commentaire non trouvé"
            });
        }

        // Vérifier que le commentaire appartient à un produit du magasin
        if (commentaire.referenceType !== 'produit') {
            return res.status(400).json({
                success: false,
                message: "Ce commentaire n'appartient pas à un produit"
            });
        }

        const produit = await Produit.findById(commentaire.referenceId);
        if (!produit || produit.magasinId.toString() !== magasinId) {
            return res.status(403).json({
                success: false,
                message: "Vous n'êtes pas autorisé à répondre à ce commentaire"
            });
        }

        commentaire.reponse = message.trim();
        commentaire.dateReponse = new Date();
        commentaire.reponseAuteur = auteurNom || "Magasin";
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: "Réponse ajoutée avec succès",
            commentaire: commentaire
        });
    } catch (error) {
        console.error("❌ Erreur ajout réponse commentaire produit:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout de la réponse"
        });
    }
};

// Supprimer un commentaire sur un produit
exports.supprimerCommentaireProduit = async (req, res) => {
    try {
        const { commentaireId, magasinId } = req.params;

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({
                success: false,
                message: "Commentaire non trouvé"
            });
        }

        // Vérifier que le commentaire appartient à un produit du magasin
        if (commentaire.referenceType !== 'produit') {
            return res.status(400).json({
                success: false,
                message: "Ce commentaire n'appartient pas à un produit"
            });
        }

        const produit = await Produit.findById(commentaire.referenceId);
        if (!produit || produit.magasinId.toString() !== magasinId) {
            return res.status(403).json({
                success: false,
                message: "Vous n'êtes pas autorisé à supprimer ce commentaire"
            });
        }

        await Commentaire.findByIdAndDelete(commentaireId);

        res.status(200).json({
            success: true,
            message: "Commentaire supprimé avec succès"
        });
    } catch (error) {
        console.error("❌ Erreur suppression commentaire produit:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la suppression du commentaire"
        });
    }
};