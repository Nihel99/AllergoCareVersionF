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
    adresseCabinet: { type: String, required: true },
    telephoneCabinet: { type: String, required: true },
    estVerifie: { type: Boolean, default: false },
    
    // OTP
    codeOTP: { type: String },
    expirationOTP: { type: Date }
}, { timestamps: true });

module.exports = mongoose.models.Medecin || mongoose.model('Medecin', medecinSchema);