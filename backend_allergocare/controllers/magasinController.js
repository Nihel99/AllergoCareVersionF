const Produit = require('../models/Produit');
const Magasin = require('../models/Magasin');
const Commentaire = require('../models/Commentaire');
const Commande = require('../models/Commande');
const NotificationMagasin = require('../models/NotificationMagasin');
const NotificationUtilisateur = require('../models/NotificationUtilisateur');
const PersonneAllergique = require('../models/PersonneAllergique');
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

// Récupérer tous les produits actifs (tous magasins)
exports.getTousLesProduits = async (req, res) => {
    try {
        const produits = await Produit.find({ estActif: true }).sort({ dateAjout: -1 });
        res.status(200).json({ success: true, produits });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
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
// ==================== GESTION DES NOTIFICATIONS MAGASIN ====================

// Récupérer les notifications d'un magasin
exports.getNotificationsMagasin = async (req, res) => {
    try {
        const magasinId = req.user?.id;

        if (!magasinId) {
            return res.status(400).json({
                success: false,
                message: "ID du magasin requis"
            });
        }

        const notifications = await NotificationMagasin.find({ magasinId })
            .populate('utilisateurId', 'nom prenom email')
            .populate('produitId', 'nom photoUrl')
            .sort({ dateCreation: -1 });

        res.status(200).json({
            success: true,
            notifications
        });
    } catch (error) {
        console.error("❌ Erreur récupération notifications magasin:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la récupération des notifications"
        });
    }
};

// Marquer une notification comme lue
exports.marquerNotificationLue = async (req, res) => {
    try {
        const { notificationId } = req.params;
        const magasinId = req.user?.id;

        if (!magasinId) {
            return res.status(400).json({
                success: false,
                message: "ID du magasin requis"
            });
        }

        const notification = await NotificationMagasin.findOneAndUpdate(
            { _id: notificationId, magasinId: magasinId },
            { estLue: true },
            { new: true }
        );

        if (!notification) {
            return res.status(404).json({
                success: false,
                message: "Notification non trouvée"
            });
        }

        res.status(200).json({
            success: true,
            message: "Notification marquée comme lue",
            notification
        });
    } catch (error) {
        console.error("❌ Erreur marquage notification:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors du marquage de la notification"
        });
    }
};

// Compter les notifications non lues
exports.compterNotificationsNonLues = async (req, res) => {
    try {
        const magasinId = req.user?.id;

        if (!magasinId) {
            return res.status(400).json({
                success: false,
                message: "ID du magasin requis"
            });
        }

        const count = await NotificationMagasin.countDocuments({
            magasinId: magasinId,
            estLue: false
        });

        res.status(200).json({
            success: true,
            count
        });
    } catch (error) {
        console.error("❌ Erreur comptage notifications:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors du comptage des notifications"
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

        // Créer une notification pour le magasin
        const produit = await Produit.findById(produitId);
        if (produit && produit.magasinId) {
            const utilisateur = await PersonneAllergique.findById(utilisateurId);

            const notification = new NotificationMagasin({
                magasinId: produit.magasinId,
                type: 'commentaire',
                titre: 'Nouveau commentaire',
                message: `${utilisateurNom || 'Un utilisateur'} a commenté votre produit "${produit.nom}"`,
                utilisateurId: utilisateurId,
                utilisateurNom: utilisateurNom || 'Utilisateur',
                produitId: produitId,
                produitNom: produit.nom,
                commentaireId: nouveauCommentaire._id
            });

            await notification.save();
            console.log("🔔 Notification commentaire créée pour magasin:", produit.magasinId);
        }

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

        if (!commentaireId) {
            return res.status(400).json({
                success: false,
                message: "L'identifiant du commentaire est requis pour répondre"
            });
        }
        
        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({
                success: false,
                message: "Commentaire non trouvé"
            });
        }
        
        commentaire.reponse = message.trim();
        commentaire.reponseAuteur = magasinId || 'Magasin';
        commentaire.dateReponse = new Date();
        await commentaire.save();

        // Mettre à jour le compteur de commentaires du produit
        const commentaireCount = await Commentaire.countDocuments({
            referenceType: 'produit',
            referenceId: produitId
        });
        await Produit.findByIdAndUpdate(produitId, {
            commentaires: commentaireCount
        });
        console.log(`🔢 Compteur commentaires mis à jour pour produit ${produitId}: ${commentaireCount}`);

        const produit = await Produit.findById(produitId);
        const utilisateur = await PersonneAllergique.findById(commentaire.utilisateurId);

        if (produit && utilisateur) {
            const notificationUtilisateur = new NotificationUtilisateur({
                utilisateurId: utilisateur._id,
                type: 'commentaire',
                titre: 'Le magasin a répondu à votre commentaire',
                message: `Le magasin a répondu à votre commentaire sur "${produit.nom}"`,
                produitId: produit._id,
                produitNom: produit.nom,
                magasinId: magasinId || undefined,
                commentaireId: commentaire._id,
            });

            await notificationUtilisateur.save();
            console.log("🔔 Notification utilisateur créée pour:", utilisateur.email);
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
// Modifier un commentaire utilisateur ou magasin
exports.modifierCommentaireProduit = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const { message } = req.body;
        const utilisateurId = req.user?.id;

        if (!message || message.trim() === '') {
            return res.status(400).json({ success: false, message: 'Le message ne peut pas être vide' });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        // Vérifier que l'utilisateur est l'auteur du commentaire
        if (commentaire.utilisateurId.toString() !== utilisateurId) {
            return res.status(403).json({ success: false, message: 'Vous ne pouvez modifier que vos propres commentaires' });
        }

        commentaire.message = message.trim();
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: 'Commentaire modifié avec succès',
            commentaire
        });
    } catch (error) {
        console.error('❌ Erreur modification commentaire:', error);
        res.status(500).json({ success: false, message: 'Erreur lors de la modification du commentaire' });
    }
};

exports.supprimerCommentaireProduit = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const utilisateurId = req.user?.id;

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        // Vérifier que l'utilisateur est l'auteur du commentaire
        if (commentaire.utilisateurId.toString() !== utilisateurId) {
            return res.status(403).json({ success: false, message: 'Vous ne pouvez supprimer que vos propres commentaires' });
        }

        await Commentaire.findByIdAndDelete(commentaireId);

        const commentaireCount = await Commentaire.countDocuments({
            referenceType: 'produit',
            referenceId: produitId
        });
        await Produit.findByIdAndUpdate(produitId, {
            commentaires: commentaireCount
        });

        res.status(200).json({
            success: true,
            message: 'Commentaire supprimé avec succès'
        });
    } catch (error) {
        console.error('❌ Erreur suppression commentaire:', error);
        res.status(500).json({ success: false, message: 'Erreur lors de la suppression du commentaire' });
    }
};

exports.modifierReponseCommentaireProduit = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const { message, magasinId } = req.body;

        if (!message || message.trim() === '') {
            return res.status(400).json({ success: false, message: 'La réponse ne peut pas être vide' });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        commentaire.reponse = message.trim();
        commentaire.reponseAuteur = magasinId || commentaire.reponseAuteur || 'Magasin';
        commentaire.dateReponse = new Date();
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: 'Réponse modifiée avec succès',
            commentaire
        });
    } catch (error) {
        console.error('❌ Erreur modification réponse:', error);
        res.status(500).json({ success: false, message: 'Erreur lors de la modification de la réponse' });
    }
};

exports.supprimerReponseCommentaireProduit = async (req, res) => {
    try {
        const { commentaireId } = req.params;

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        commentaire.reponse = null;
        commentaire.reponseAuteur = null;
        commentaire.dateReponse = null;
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: 'Réponse supprimée avec succès',
            commentaire
        });
    } catch (error) {
        console.error('❌ Erreur suppression réponse:', error);
        res.status(500).json({ success: false, message: 'Erreur lors de la suppression de la réponse' });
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
        const { utilisateurId, utilisateurNom } = req.body;

        const produit = await Produit.findById(produitId);
        if (!produit) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé"
            });
        }

        produit.likes = (produit.likes || 0) + 1;
        await produit.save();

        // Créer une notification pour le magasin
        if (produit.magasinId) {
            const utilisateur = await PersonneAllergique.findById(utilisateurId);

            const notification = new NotificationMagasin({
                magasinId: produit.magasinId,
                type: 'like',
                titre: 'Nouveau like',
                message: `${utilisateurNom || 'Un utilisateur'} a aimé votre produit "${produit.nom}"`,
                utilisateurId: utilisateurId,
                utilisateurNom: utilisateurNom || 'Utilisateur',
                produitId: produitId,
                produitNom: produit.nom
            });

            await notification.save();
            console.log("🔔 Notification like créée pour magasin:", produit.magasinId);
        }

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

// Créer une commande
exports.creerCommande = async (req, res) => {
    try {
        const { produitId, utilisateurId, quantite, adresseLivraison } = req.body;

        if (!produitId || !utilisateurId || !quantite || !adresseLivraison) {
            return res.status(400).json({
                success: false,
                message: "Tous les champs sont requis"
            });
        }

        if (quantite <= 0) {
            return res.status(400).json({
                success: false,
                message: "La quantité doit être supérieure à 0"
            });
        }

        // Vérifier que le produit existe et est actif
        const produit = await Produit.findById(produitId);
        if (!produit || !produit.estActif) {
            return res.status(404).json({
                success: false,
                message: "Produit non trouvé ou inactif"
            });
        }

        // Vérifier que l'utilisateur existe
        const utilisateur = await PersonneAllergique.findById(utilisateurId);
        if (!utilisateur) {
            return res.status(404).json({
                success: false,
                message: "Utilisateur non trouvé"
            });
        }

        // Calculer le prix total
        const prixTotal = produit.prix * quantite;

        // Créer la commande
        const nouvelleCommande = new Commande({
            produitId: produitId,
            utilisateurId: utilisateurId,
            magasinId: produit.magasinId,
            quantite: quantite,
            prixUnitaire: produit.prix,
            prixTotal: prixTotal,
            adresseLivraison: adresseLivraison,
            statut: 'en_attente',
            dateCommande: new Date()
        });

        await nouvelleCommande.save();

        // Créer une notification pour le magasin
        const notification = new NotificationMagasin({
            magasinId: produit.magasinId,
            type: 'commande',
            titre: 'Nouvelle commande',
            message: `${utilisateur.nom} ${utilisateur.prenom} a commandé ${quantite}x "${produit.nom}" pour ${prixTotal.toFixed(2)}€`,
            utilisateurId: utilisateurId,
            utilisateurNom: `${utilisateur.nom} ${utilisateur.prenom}`,
            produitId: produitId,
            produitNom: produit.nom,
            commandeId: nouvelleCommande._id
        });

        await notification.save();
        console.log("🔔 Notification commande créée pour magasin:", produit.magasinId);

        res.status(201).json({
            success: true,
            message: "Commande créée avec succès",
            commande: nouvelleCommande
        });
    } catch (error) {
        console.error("❌ Erreur création commande:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la création de la commande"
        });
    }
};

// Obtenir les commandes d'un magasin
exports.getCommandesMagasin = async (req, res) => {
    try {
        const magasinId = req.user?.id;

        if (!magasinId) {
            return res.status(400).json({
                success: false,
                message: "ID du magasin requis"
            });
        }

        const commandes = await Commande.find({ magasinId })
            .populate('produitId', 'nom description prix photoUrl')
            .populate('utilisateurId', 'nom prenom email telephone')
            .sort({ dateCommande: -1 });

        res.status(200).json({
            success: true,
            commandes
        });
    } catch (error) {
        console.error("❌ Erreur récupération commandes magasin:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de la récupération des commandes"
        });
    }
};