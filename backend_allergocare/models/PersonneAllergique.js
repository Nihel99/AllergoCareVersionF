const mongoose = require('mongoose');

const personneAllergiqueSchema = new mongoose.Schema({
    nom: { type: String, required: true },
    prenom: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },
    allergies: { type: [String], default: [] },
    estVerifie: { type: Boolean, default: false },
    estAccepte: { type: Boolean, default: true }, // Auto-accepté
    statut: { 
        type: String, 
        enum: ['accepte'],
        default: 'accepte'
    },
    dateInscription: { type: Date, default: Date.now },
    
    // OTP
    codeOTP: { type: String },
    expirationOTP: { type: Date }
}, { timestamps: true });

module.exports = mongoose.models.PersonneAllergique || 
    mongoose.model('PersonneAllergique', personneAllergiqueSchema);