const mongoose = require('mongoose');

const medecinSchema = new mongoose.Schema({
    nom: { type: String, required: true },
    prenom: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },
    specialite: { 
        type: String, 
        required: true,
        enum: ['Allergologue', 'Nutritionniste']
    },
    adresseCabinet: { 
        type: String, 
        required: true,
        validate: {
            validator: function(v) {
                return v.startsWith('https://maps.app.goo.gl/') || 
                       v.startsWith('https://www.google.com/maps/') ||
                       v.startsWith('http://maps.google.com/') ||
                       v.startsWith('https://goo.gl/maps/');
            },
            message: props => `L'adresse doit être un lien de partage Google Maps valide`
        }
    },
    telephoneCabinet: { 
        type: String, 
        required: true,
        validate: {
            validator: function(v) {
                return /^\d{8}$/.test(v);
            },
            message: props => `Le téléphone doit contenir exactement 8 chiffres`
        }
    },
    photoUrl: { type: String, default: null },
    estVerifie: { type: Boolean, default: false },
    estAccepte: { type: Boolean, default: false },
    statut: { 
        type: String, 
        enum: ['en_attente', 'accepte', 'refuse'],
        default: 'en_attente'
    },
    messageRejet: { type: String },
    dateInscription: { type: Date, default: Date.now },
    dateAcceptation: { type: Date },
    codeOTP: { type: String },
    expirationOTP: { type: Date },
    // Nouveau champ pour stocker la vérification annuaire
    verificationAnnuaire: {
        existeDansAnnuaire: { type: Boolean, default: false },
        niveau: { type: String, enum: ['complet', 'partiel', 'email_seul', 'aucun'], default: 'aucun' },
        messageVerification: { type: String },
        detailsAnnuaire: { type: Object, default: null },
        emailCorrespond: { type: Boolean, default: false },
        suggestion: { type: String }
    }
}, { timestamps: true });

module.exports = mongoose.models.Medecin || mongoose.model('Medecin', medecinSchema);