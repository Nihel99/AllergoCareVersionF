const mongoose = require('mongoose');

const personneAllergiqueSchema = new mongoose.Schema({
    nom: { type: String, required: true },
    prenom: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },

    allergies: { type: [String], default: [] },
    photoProfil: { type: String, default: "" },

    codeOTP: { type: String },
    expirationOTP: { type: Date },

    // ✅ ACTIVITÉ UTILISATEUR
    favoris: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Publication' }],
    enregistrements: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Publication' }],
    historiqueCommentaires: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Commentaire' }],

    panier: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Produit' }],

    historique: [{
      action: { type: String, required: true },
      date: { type: Date, default: Date.now }
    }], // actions avec timestamp

    estVerifie: { type: Boolean, default: false },
    statut: { type: String, enum: ['accepte'], default: 'accepte' },
    dateInscription: { type: Date, default: Date.now }

}, { timestamps: true });

module.exports = mongoose.model('PersonneAllergique', personneAllergiqueSchema);