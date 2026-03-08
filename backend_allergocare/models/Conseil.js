const mongoose = require('mongoose');

const conseilSchema = new mongoose.Schema({
    titre: { 
        type: String, 
        required: [true, "Le titre est requis"] 
    },
    contenu: { 
        type: String, 
        required: [true, "Le contenu est requis"] 
    },
    imageUrl: { 
        type: String,
        default: null 
    },
    auteurEmail: { 
        type: String, 
        required: [true, "L'email de l'auteur est requis"],
        match: [/^\S+@\S+\.\S+$/, "Email invalide"]
    },
    createdAt: { 
        type: Date, 
        default: Date.now 
    }
});

module.exports = mongoose.models.Conseil || mongoose.model('Conseil', conseilSchema);