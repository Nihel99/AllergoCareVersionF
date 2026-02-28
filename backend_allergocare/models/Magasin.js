const mongoose = require('mongoose');

const magasinSchema = new mongoose.Schema({
    nomresponsable: { type: String, required: true },
    prenomresponsable: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },
    nomBoutique: { type: String, required: true },
    typeMagasin: {
        type: String,
        required: true,
        enum: ['Grande surface', 'Magasin bio', 'Pharmacie', 'Boutique bio', 'Health food store']
    },
    numeroPatente: { 
        type: String, 
        required: true, 
        unique: true 
    },
    adresseMagasin: { type: String, required: true },
    telephoneMagasin: { type: String, required: true },
    estVerifie: { type: Boolean, default: false },
    
    // OTP
    codeOTP: { type: String },
    expirationOTP: { type: Date }
}, { timestamps: true });

module.exports = mongoose.models.Magasin || mongoose.model('Magasin', magasinSchema);