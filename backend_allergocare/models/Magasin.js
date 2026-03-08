const mongoose = require('mongoose');

const magasinSchema = new mongoose.Schema({
    nomresponsable: { type: String, required: true },
    prenomresponsable: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },
    nomMagasin: { type: String, required: true }, // Changé de nomBoutique à nomMagasin
    typeMagasin: {
        type: String,
        required: true,
        enum: ['Grande surface', 'Magasin bio', 'Pharmacie', 'Boutique bio', 'Health food store']
    },
    photoCarteFiscale: { type: String, required: true },
    adresseMagasin: { type: String, required: true },
    telephoneMagasin: { type: String, required: true },
    emailMagasin: { type: String, required: true }, // Nouveau champ email du magasin
    estVerifie: { type: Boolean, default: false },
    estAccepte: { type: Boolean, default: false },
    statut: { 
        type: String, 
        enum: ['en_attente', 'accepte', 'refuse'],
        default: 'en_attente'
    },
    messageRejet: { type: String },
    
    // Statistiques
    produitsActifs: { type: Number, default: 0 },
    
    // Logo
    logoUrl: { type: String, default: null },
    
    // Dates
    dateInscription: { type: Date, default: Date.now },
    dateAcceptation: { type: Date },
    
    // OTP
    codeOTP: { type: String },
    expirationOTP: { type: Date }
}, { timestamps: true });

module.exports = mongoose.models.Magasin || mongoose.model('Magasin', magasinSchema);