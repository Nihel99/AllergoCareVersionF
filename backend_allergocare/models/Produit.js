const mongoose = require('mongoose'); // ← LIGNE MANQUANTE AJOUTÉE

const produitSchema = new mongoose.Schema({
    nom: { type: String, required: true },
    description: { type: String, required: true },
    ingredients: [{ type: String }],
    prix: { type: Number, required: true, min: 0 },
    categories: [{ 
        type: String,
        enum: ['Bio', 'Sans gluten', 'Sans lactose', 'Sans arachides', 'Sans œufs', 'Sans soja', 'Sans fruits de mer']
    }],
    photoUrl: { type: String, default: null },
    magasinId: { type: mongoose.Schema.Types.ObjectId, ref: 'Magasin', required: true },
    estActif: { type: Boolean, default: true },
    dateAjout: { type: Date, default: Date.now },
    likes: { type: Number, default: 0 },
    commentaires: { type: Number, default: 0 },
    avis: [{
        utilisateurId: { type: mongoose.Schema.Types.ObjectId, ref: 'PersonneAllergique' },
        note: { type: Number, min: 1, max: 5 },
        commentaire: String,
        date: { type: Date, default: Date.now }
    }]
}, { timestamps: true });
module.exports = mongoose.models.Produit || mongoose.model('Produit', produitSchema);