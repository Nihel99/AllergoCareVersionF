const Publication = require('../models/Publication');
const Commentaire = require('../models/Commentaire');
const fs = require('fs');
const path = require('path');

// --- PUBLIER UNE PUBLICATION ---
exports.publierPublication = async (req, res) => {
    try {
        console.log("📥 Données publication reçues:", req.body);
        console.log("📁 Fichier reçu:", req.file);
        
        // Extraire les allergies du body (si envoyées en JSON string)
        let allergies = [];
        if (req.body.allergies) {
            try {
                allergies = typeof req.body.allergies === 'string' 
                    ? JSON.parse(req.body.allergies) 
                    : req.body.allergies;
            } catch (e) {
                console.log("Erreur parsing allergies:", e);
            }
        }
        
        const publicationData = {
            titre: req.body.titre,
            contenu: req.body.contenu,
            auteurEmail: req.body.email || req.body.auteurEmail,
            auteurNom: req.body.auteurNom || (req.body.email ? req.body.email.split('@')[0] : 'Utilisateur'),
            couleur: req.body.couleur || '#4CAF86',
            taillePolice: req.body.taillePolice ? parseInt(req.body.taillePolice) : 14,
            allergies: allergies,
            imageUrl: req.file ? `/images/publications/${req.file.filename}` : null,
            createdAt: new Date(),
            likes: 0,
            commentaires: 0
        };

        // Vérification des champs obligatoires
        if (!publicationData.titre || !publicationData.contenu || !publicationData.auteurEmail) {
            return res.status(400).json({ 
                succes: false, 
                message: "Titre, contenu et email sont obligatoires" 
            });
        }

        const nouvellePublication = new Publication(publicationData);
        await nouvellePublication.save();

        res.status(201).json({ 
            succes: true, 
            publication: nouvellePublication 
        });
    } catch (e) {
        console.error("❌ Erreur publication:", e);
        res.status(500).json({ 
            succes: false, 
            error: e.message 
        });
    }
};

// --- GET TOUTES LES PUBLICATIONS ---
exports.getToutesPublications = async (req, res) => {
    try {
        const publications = await Publication.find().sort({ createdAt: -1 });
        res.status(200).json(publications);
    } catch (e) {
        console.error("❌ Erreur récupération publications:", e);
        res.status(500).json({ error: e.message });
    }
};

// --- GET PUBLICATIONS PAR AUTEUR ---
exports.getPublicationsParAuteur = async (req, res) => {
    try {
        const publications = await Publication.find({ 
            auteurEmail: req.params.email 
        }).sort({ createdAt: -1 });
        res.status(200).json(publications);
    } catch (e) {
        console.error("❌ Erreur récupération publications par auteur:", e);
        res.status(500).json({ error: e.message });
    }
};

// --- SUPPRIMER UNE PUBLICATION ---
exports.supprimerPublication = async (req, res) => {
    try {
        const { id } = req.params;
        
        const publication = await Publication.findById(id);
        
        if (!publication) {
            return res.status(404).json({
                succes: false,
                message: "Publication non trouvée"
            });
        }

        // Supprimer les commentaires associés
        await Commentaire.deleteMany({ 
            referenceType: 'publication', 
            referenceId: id 
        });

        // Supprimer l'image associée si elle existe
        if (publication.imageUrl) {
            const imagePath = path.join(__dirname, '..', publication.imageUrl);
            if (fs.existsSync(imagePath)) {
                fs.unlinkSync(imagePath);
                console.log("🗑️ Image supprimée:", imagePath);
            }
        }

        await Publication.findByIdAndDelete(id);
        
        res.status(200).json({
            succes: true,
            message: "Publication supprimée avec succès"
        });

    } catch (err) {
        console.error("❌ Erreur suppression publication:", err);
        res.status(500).json({
            succes: false,
            message: "Erreur serveur"
        });
    }
};

// --- MODIFIER UNE PUBLICATION ---
exports.modifierPublication = async (req, res) => {
    try {
        const publicationId = req.params.id;
        let { titre, contenu, auteurEmail, couleur, taillePolice, allergies } = req.body;
        
        // Vérifier si la publication existe
        const publication = await Publication.findById(publicationId);
        if (!publication) {
            return res.status(404).json({ 
                success: false, 
                message: 'Publication non trouvée' 
            });
        }
        
        // Vérifier que l'utilisateur est l'auteur
        if (publication.auteurEmail !== auteurEmail) {
            return res.status(403).json({ 
                success: false, 
                message: 'Vous n\'êtes pas autorisé à modifier cette publication' 
            });
        }
        
        // Traiter les allergies
        let parsedAllergies = [];
        if (allergies) {
            try {
                parsedAllergies = typeof allergies === 'string' 
                    ? JSON.parse(allergies) 
                    : allergies;
            } catch (e) {
                parsedAllergies = publication.allergies || [];
            }
        } else {
            parsedAllergies = publication.allergies || [];
        }
        
        // Préparer les données de mise à jour
        const updateData = {
            titre: titre || publication.titre,
            contenu: contenu || publication.contenu,
            couleur: couleur || publication.couleur,
            taillePolice: taillePolice || publication.taillePolice,
            allergies: parsedAllergies,
            dateModification: new Date()
        };
        
        // Si une nouvelle image est fournie
        if (req.file) {
            // Supprimer l'ancienne image si elle existe
            if (publication.imageUrl) {
                const oldImagePath = path.join(__dirname, '..', publication.imageUrl);
                if (fs.existsSync(oldImagePath)) {
                    fs.unlinkSync(oldImagePath);
                    console.log("🗑️ Ancienne image supprimée:", oldImagePath);
                }
            }
            updateData.imageUrl = `/images/publications/${req.file.filename}`;
        }
        
        // Mettre à jour la publication
        const publicationModifiee = await Publication.findByIdAndUpdate(
            publicationId,
            updateData,
            { new: true, runValidators: true }
        );
        
        res.json({
            success: true,
            message: 'Publication modifiée avec succès',
            publication: publicationModifiee
        });
    } catch (error) {
        console.error('❌ Erreur modification publication:', error);
        res.status(500).json({ 
            success: false, 
            message: 'Erreur serveur lors de la modification' 
        });
    }
};

// ==================== GESTION DES COMMENTAIRES ====================

// Récupérer les commentaires d'une publication
exports.getCommentairesPublication = async (req, res) => {
    try {
        const { publicationId } = req.params;
        
        const commentaires = await Commentaire.find({
            referenceType: 'publication',
            referenceId: publicationId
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

// Ajouter un commentaire à une publication
exports.ajouterCommentaire = async (req, res) => {
    try {
        const { publicationId } = req.params;
        const { message, utilisateurId, utilisateurNom } = req.body;
        
        if (!message || message.trim() === "") {
            return res.status(400).json({
                success: false,
                message: "Le message ne peut pas être vide"
            });
        }
        
        const nouveauCommentaire = new Commentaire({
            referenceType: 'publication',
            referenceId: publicationId,
            utilisateurId: utilisateurId,
            utilisateurNom: utilisateurNom || "Utilisateur",
            message: message.trim(),
            dateCreation: new Date()
        });
        
        await nouveauCommentaire.save();
        
        // Mettre à jour le compteur de commentaires de la publication
        const commentaireCount = await Commentaire.countDocuments({
            referenceType: 'publication',
            referenceId: publicationId
        });
        await Publication.findByIdAndUpdate(publicationId, {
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

// Ajouter une réponse à un commentaire
exports.ajouterReponseCommentaire = async (req, res) => {
    try {
        const { commentaireId } = req.params;
        const { message, auteurNom } = req.body;
        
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
        
        commentaire.reponse = message.trim();
        commentaire.dateReponse = new Date();
        commentaire.reponseAuteur = auteurNom || "Dr. Médecin";
        await commentaire.save();
        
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

// Ajouter un like à une publication
exports.ajouterLike = async (req, res) => {
    try {
        const { publicationId } = req.params;
        
        const publication = await Publication.findById(publicationId);
        if (!publication) {
            return res.status(404).json({
                success: false,
                message: "Publication non trouvée"
            });
        }
        
        publication.likes = (publication.likes || 0) + 1;
        await publication.save();
        
        res.status(200).json({
            success: true,
            message: "Like ajouté avec succès",
            likes: publication.likes
        });
    } catch (error) {
        console.error("❌ Erreur ajout like:", error);
        res.status(500).json({
            success: false,
            message: "Erreur lors de l'ajout du like"
        });
    }
};