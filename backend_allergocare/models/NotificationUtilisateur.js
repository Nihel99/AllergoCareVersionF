const mongoose = require('mongoose');

const notificationUtilisateurSchema = new mongoose.Schema({
    utilisateurId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'PersonneAllergique',
        required: true
    },
    type: {
        type: String,
        enum: ['commentaire', 'reponse', 'autre'],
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
    produitId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Produit',
        required: true
    },
    produitNom: {
        type: String,
        required: true
    },
    magasinId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Magasin'
    },
    commentaireId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Commentaire'
    },
    lue: {
        type: Boolean,
        default: false
    },
    dateCreation: {
        type: Date,
        default: Date.now
    }
});

module.exports = mongoose.model('NotificationUtilisateur', notificationUtilisateurSchema);
