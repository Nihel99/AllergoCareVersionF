const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
    nom: { type: String, required: true },
    prenom: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    password: { type: String, required: true },
    role: { type: String, enum: ['patient', 'specialist', 'store'], default: 'patient' },
    isVerified: { type: Boolean, default: false },
    specialite: { type: String },
    nomBoutique: { type: String },
    allergies: { type: [String], default: [] } // Champ pour stocker les choix de l'utilisateur
});

// ✅ CETTE LIGNE EST CRUCIALE POUR ÉVITER L'ERREUR "OverwriteModelError"
module.exports = mongoose.models.User || mongoose.model('User', userSchema);