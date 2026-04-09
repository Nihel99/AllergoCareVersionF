const mongoose = require('mongoose');

const notificationMagasinSchema = new mongoose.Schema({
    magasinId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Magasin',
        required: true
    },
    type: {
        type: String,
        enum: ['commande', 'commentaire', 'like'],
        required: true
    },
    titre: {
        type: String,
        required: true
    },
    message: {
        type: String,
        required: true
    },
    utilisateurId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'PersonneAllergique',
        required: true
    },
    utilisateurNom: {
        type: String,
        required: true
    },
    produitId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Produit',
        required: true
    },
    produitNom: {
        type: String,
        required: true
    },
    commandeId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Commande'
    },
    commentaireId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Commentaire'
    },
    estLue: {
        type: Boolean,
        default: false
    },
    dateCreation: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('NotificationMagasin', notificationMagasinSchema);