const PersonneAllergique = require('../models/PersonneAllergique');
const Produit = require('../models/Produit');
const Commande = require('../models/Commande');
const Publication = require('../models/Publication');
const Commentaire = require('../models/Commentaire');
const NotificationMagasin = require('../models/NotificationMagasin');
const NotificationUtilisateur = require('../models/NotificationUtilisateur');

// ✅ RÉCUPÉRER LES FAVORIS DE L'UTILISATEUR
const getFavoris = async (req, res) => {
    try {
        const { email } = req.params;

        const utilisateur = await PersonneAllergique.findOne({ email })
            .populate('favoris')
            .select('favoris');

        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        res.status(200).json({
            success: true,
            favoris: utilisateur.favoris || []
        });
    } catch (error) {
        console.error('Erreur récupération favoris:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ AJOUTER UNE PUBLICATION AUX FAVORIS
const ajouterFavoris = async (req, res) => {
    try {
        const { email, publicationId } = req.body;

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        if (!utilisateur.favoris.includes(publicationId)) {
            utilisateur.favoris.push(publicationId);
            await utilisateur.save();
        }

        res.status(200).json({
            success: true,
            message: 'Publication ajoutée aux favoris'
        });
    } catch (error) {
        console.error('Erreur ajout favoris:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ RÉCUPÉRER LES ENREGISTREMENTS DE L'UTILISATEUR
const getEnregistrements = async (req, res) => {
    try {
        const { email } = req.params;

        const utilisateur = await PersonneAllergique.findOne({ email })
            .populate('enregistrements')
            .select('enregistrements');

        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        res.status(200).json({
            success: true,
            enregistrements: utilisateur.enregistrements || []
        });
    } catch (error) {
        console.error('Erreur récupération enregistrements:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ AJOUTER UNE PUBLICATION AUX ENREGISTREMENTS
const ajouterEnregistrement = async (req, res) => {
    try {
        const { email, publicationId } = req.body;

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        if (!utilisateur.enregistrements.includes(publicationId)) {
            utilisateur.enregistrements.push(publicationId);
            await utilisateur.save();
        }

        res.status(200).json({
            success: true,
            message: 'Publication enregistrée'
        });
    } catch (error) {
        console.error('Erreur ajout enregistrement:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ RÉCUPÉRER L'HISTORIQUE DE L'UTILISATEUR
const getHistorique = async (req, res) => {
    try {
        const { email } = req.params;

        const utilisateur = await PersonneAllergique.findOne({ email })
            .select('historique');

        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        res.status(200).json({
            success: true,
            historique: utilisateur.historique || []
        });
    } catch (error) {
        console.error('Erreur récupération historique:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ AJOUTER UNE ACTION À L'HISTORIQUE
const ajouterHistorique = async (req, res) => {
    try {
        const { email, action, date } = req.body;

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ succes: false, message: 'Utilisateur non trouvé' });
        }

        utilisateur.historique.push({
            action: action,
            date: date ? new Date(date) : new Date()
        });

        await utilisateur.save();

        res.status(201).json({
            success: true,
            message: 'Action ajoutée à l\'historique'
        });
    } catch (error) {
        console.error('Erreur ajout historique:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ RÉCUPÉRER LE PANIER DE L'UTILISATEUR
const getPanier = async (req, res) => {
    try {
        const { email } = req.params;

        console.log("📦 Récupération panier pour email:", email);

        const utilisateur = await PersonneAllergique.findOne({ email })
            .populate('panier')
            .select('panier');

        if (!utilisateur) {
            console.error("❌ Utilisateur non trouvé pour email:", email);
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        console.log("✅ Panier récupéré:", utilisateur.panier);

        res.status(200).json({
            success: true,
            panier: utilisateur.panier || []
        });
    } catch (error) {
        console.error('❌ Erreur récupération panier:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur', error: error.message });
    }
};

// ✅ AJOUTER UN PRODUIT AU PANIER
const ajouterAuPanier = async (req, res) => {
    try {
        const { email, produitId } = req.body;
        
        console.log("🛒 Ajout au panier - Email:", email, "ProduitId:", produitId);

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            console.error("❌ Utilisateur non trouvé pour email:", email);
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        // Vérifier si le produit existe
        const produit = await Produit.findById(produitId);
        if (!produit) {
            console.error("❌ Produit non trouvé pour id:", produitId);
            return res.status(404).json({ success: false, message: 'Produit non trouvé' });
        }

        if (!utilisateur.panier.includes(produitId)) {
            utilisateur.panier.push(produitId);
            await utilisateur.save();
            console.log("✅ Produit ajouté au panier. Panier actualisé:", utilisateur.panier);
        } else {
            console.log("ℹ️ Produit déjà dans le panier");
        }

        // Retourner le panier avec les détails complets des produits
        const panierRempli = await PersonneAllergique.findOne({ email }).populate('panier');
        
        res.status(200).json({
            success: true,
            message: 'Produit ajouté au panier',
            panier: panierRempli.panier
        });
    } catch (error) {
        console.error('❌ Erreur ajout panier:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur', error: error.message });
    }
};

// ✅ CRÉER UNE COMMANDE
const creerCommande = async (req, res) => {
    try {
        const { produit_id, utilisateur_id, quantite, adresse_livraison } = req.body;

        // Vérifier que le produit existe
        const produit = await Produit.findById(produit_id);
        if (!produit) {
            return res.status(404).json({ success: false, message: 'Produit non trouvé' });
        }

        // Calculer les prix
        const prixUnitaire = produit.prix;
        const prixTotal = prixUnitaire * quantite;

        // Créer la commande
        const nouvelleCommande = new Commande({
            produitId: produit_id,
            magasinId: produit.magasinId,
            utilisateurId: utilisateur_id,
            quantite: quantite,
            adresseLivraison: adresse_livraison,
            prixUnitaire: prixUnitaire,
            prixTotal: prixTotal,
            dateCommande: new Date()
        });

        await nouvelleCommande.save();

        res.status(201).json({
            success: true,
            message: 'Commande créée avec succès',
            commande: nouvelleCommande
        });
    } catch (error) {
        console.error('Erreur création commande:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ RÉCUPÉRER LES NOTIFICATIONS DE L'UTILISATEUR
const getNotifications = async (req, res) => {
    try {
        const { email } = req.params;

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        const notifications = await NotificationUtilisateur.find({ utilisateurId: utilisateur._id })
            .sort({ dateCreation: -1 });

        res.status(200).json({
            success: true,
            notifications: notifications.map((notif) => ({
                id: notif._id.toString(),
                titre: notif.titre,
                message: notif.message,
                type: notif.type,
                produitId: notif.produitId ? notif.produitId.toString() : null,
                produitNom: notif.produitNom,
                magasinId: notif.magasinId ? notif.magasinId.toString() : null,
                commentaireId: notif.commentaireId ? notif.commentaireId.toString() : null,
                lue: notif.lue,
                date: notif.dateCreation.toISOString(),
            }))
        });
    } catch (error) {
        console.error('Erreur récupération notifications:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ MARQUER UNE NOTIFICATION COMME LUE
const marquerNotificationCommeLue = async (req, res) => {
    try {
        const { email, notificationId } = req.body;

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ success: false, message: 'Utilisateur non trouvé' });
        }

        const notification = await NotificationUtilisateur.findOneAndUpdate(
            { _id: notificationId, utilisateurId: utilisateur._id },
            { lue: true },
            { new: true }
        );

        if (!notification) {
            return res.status(404).json({ success: false, message: 'Notification non trouvée' });
        }

        res.status(200).json({
            success: true,
            message: 'Notification marquée comme lue'
        });
    } catch (error) {
        console.error('Erreur marquage notification:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ RÉPONDRE À LA RÉPONSE DU MAGASIN
const repondreCommentaireUtilisateur = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const { message, utilisateurId, utilisateurNom } = req.body;

        console.log('🔄 Tentative de réponse utilisateur:', { produitId, commentaireId, utilisateurId, utilisateurNom });

        if (!message || message.trim() === '') {
            return res.status(400).json({ success: false, message: 'Le message ne peut pas être vide' });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        if (!commentaire.reponse || commentaire.reponse.trim() === '') {
            return res.status(400).json({
                success: false,
                message: 'Le magasin n’a pas encore répondu à ce commentaire'
            });
        }

        commentaire.reponseUtilisateur = message.trim();
        commentaire.reponseUtilisateurAuteur = utilisateurNom || 'Utilisateur';
        commentaire.dateReponseUtilisateur = new Date();
        await commentaire.save();

        console.log('💾 Commentaire mis à jour avec réponse utilisateur');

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
        if (produit && produit.magasinId) {
            const notificationMagasin = new NotificationMagasin({
                magasinId: produit.magasinId,
                type: 'commentaire',
                titre: 'Réponse utilisateur à votre réponse',
                message: `${utilisateurNom || 'Un utilisateur'} a répondu à votre réponse sur "${produit.nom}"`,
                utilisateurId: utilisateurId,
                utilisateurNom: utilisateurNom || 'Utilisateur',
                produitId: produit._id,
                produitNom: produit.nom,
                commentaireId: commentaire._id
            });
            await notificationMagasin.save();
            console.log('🔔 Notification magasin créée pour réponse utilisateur:', notificationMagasin._id);
        }

        res.status(200).json({
            success: true,
            message: 'Réponse utilisateur ajoutée avec succès',
            commentaire: commentaire
        });
    } catch (error) {
        console.error('❌ Erreur réponse utilisateur:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

// ✅ MODIFIER LE COMMENTAIRE DE L'UTILISATEUR SUR UN PRODUIT
const modifierCommentaireProduit = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const { message } = req.body;

        if (!message || message.trim() === '') {
            return res.status(400).json({ success: false, message: 'Le message ne peut pas être vide' });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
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

// ✅ SUPPRIMER LE COMMENTAIRE DE L'UTILISATEUR SUR UN PRODUIT
const supprimerCommentaireProduit = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;

        const commentaire = await Commentaire.findByIdAndDelete(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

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

const modifierReponseUtilisateurCommentaire = async (req, res) => {
    try {
        const { produitId, commentaireId } = req.params;
        const { message, utilisateurNom } = req.body;

        if (!message || message.trim() === '') {
            return res.status(400).json({ success: false, message: 'Le message ne peut pas être vide' });
        }

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        commentaire.reponseUtilisateur = message.trim();
        commentaire.reponseUtilisateurAuteur = utilisateurNom || commentaire.reponseUtilisateurAuteur || 'Utilisateur';
        commentaire.dateReponseUtilisateur = new Date();
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: 'Réponse utilisateur modifiée avec succès',
            commentaire: commentaire
        });
    } catch (error) {
        console.error('❌ Erreur modification réponse utilisateur:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

const supprimerReponseUtilisateurCommentaire = async (req, res) => {
    try {
        const { commentaireId } = req.params;

        const commentaire = await Commentaire.findById(commentaireId);
        if (!commentaire) {
            return res.status(404).json({ success: false, message: 'Commentaire non trouvé' });
        }

        commentaire.reponseUtilisateur = null;
        commentaire.reponseUtilisateurAuteur = null;
        commentaire.dateReponseUtilisateur = null;
        await commentaire.save();

        res.status(200).json({
            success: true,
            message: 'Réponse utilisateur supprimée avec succès',
            commentaire: commentaire
        });
    } catch (error) {
        console.error('❌ Erreur suppression réponse utilisateur:', error);
        res.status(500).json({ success: false, message: 'Erreur serveur' });
    }
};

module.exports = {
    getFavoris,
    ajouterFavoris,
    getEnregistrements,
    ajouterEnregistrement,
    getHistorique,
    ajouterHistorique,
    getPanier,
    ajouterAuPanier,
    creerCommande,
    getNotifications,
    marquerNotificationCommeLue,
    repondreCommentaireUtilisateur,
    modifierCommentaireProduit,
    supprimerCommentaireProduit,
    modifierReponseUtilisateurCommentaire,
    supprimerReponseUtilisateurCommentaire
};