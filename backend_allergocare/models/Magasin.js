const mongoose = require('mongoose');

const magasinSchema = new mongoose.Schema({
    nomresponsable: { type: String, required: true },
    prenomresponsable: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    motDePasse: { type: String, required: true },
    nomMagasin: { type: String, required: true },
    adresseMapUrl: { type: String, required: true },
    telephoneMagasin: { 
        type: String, 
        required: true,
        validate: {
            validator: function(v) {
                return /^\d{8}$/.test(v);
            },
            message: props => `${props.value} n'est pas un numéro valide (8 chiffres requis)`
        }
    },
    emailMagasin: { type: String, required: true },
    photoCarteFiscale: { type: String, required: true },
    estVerifie: { type: Boolean, default: false },
    estAccepte: { type: Boolean, default: false },
    statut: { 
        type: String, 
        enum: ['en_attente', 'accepte', 'refuse'],
        default: 'en_attente'
    },
    messageRejet: { type: String },
    produitsActifs: { type: Number, default: 0 },
    logoUrl: { type: String, default: null },
    dateInscription: { type: Date, default: Date.now },
    dateAcceptation: { type: Date },
    codeOTP: { type: String },
    expirationOTP: { type: Date }
}, { timestamps: true });

module.exports = mongoose.models.Magasin || mongoose.model('Magasin', magasinSchema);