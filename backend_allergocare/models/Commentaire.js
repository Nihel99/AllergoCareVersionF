const mongoose = require('mongoose');

const commentaireSchema = new mongoose.Schema({
    referenceType: { 
        type: String, 
        required: true,
        enum: ['publication', 'post', 'produit']
    },
    referenceId: { 
        type: mongoose.Schema.Types.ObjectId, 
        required: true,
        refPath: 'referenceType'
    },
    utilisateurId: { 
        type: mongoose.Schema.Types.ObjectId,
        required: true
    },
    utilisateurNom: { 
        type: String, 
        required: true,
        default: 'Utilisateur'
    },
    message: { 
        type: String, 
        required: true,
        trim: true
    },
    dateCreation: { 
        type: Date, 
        default: Date.now 
    },
    reponse: { 
        type: String, 
        default: null 
    },
    dateReponse: { 
        type: Date, 
        default: null 
    },
    reponseAuteur: { 
        type: String, 
        default: null 
    },
    reponseUtilisateur: {
        type: String,
        default: null
    },
    dateReponseUtilisateur: {
        type: Date,
        default: null
    },
    reponseUtilisateurAuteur: {
        type: String,
        default: null
    }
});

module.exports = mongoose.models.Commentaire || mongoose.model('Commentaire', commentaireSchema);