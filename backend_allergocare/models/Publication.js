const mongoose = require('mongoose');

const publicationSchema = new mongoose.Schema({
    titre: { 
        type: String, 
        required: [true, "Le titre est requis"],
        trim: true
    },
    contenu: { 
        type: String, 
        required: [true, "Le contenu est requis"],
        trim: true
    },
    imageUrl: { 
        type: String,
        default: null 
    },
    auteurEmail: { 
        type: String, 
        required: [true, "L'email de l'auteur est requis"],
        match: [/^\S+@\S+\.\S+$/, "Email invalide"],
        index: true
    },
    auteurNom: { 
        type: String, 
        default: function() {
            return this.auteurEmail ? this.auteurEmail.split('@')[0] : 'Utilisateur';
        }
    },
    couleur: { 
        type: String, 
        default: '#4CAF86',
        match: [/^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$/, "Couleur hexadécimale invalide"]
    },
    taillePolice: { 
        type: Number, 
        default: 14,
        min: 10,
        max: 24
    },
    likes: { 
        type: Number, 
        default: 0,
        min: 0
    },
    commentaires: { 
        type: Number, 
        default: 0,
        min: 0
    },
    allergies: { 
        type: [String], 
        default: [],
        index: true
    },
    createdAt: { 
        type: Date, 
        default: Date.now,
        index: true
    },
    dateModification: { 
        type: Date, 
        default: null
    }
}, {
    timestamps: false,
    toJSON: { virtuals: true },
    toObject: { virtuals: true }
});

// Virtual pour formater la date
publicationSchema.virtual('dateCreationFormatted').get(function() {
    return this.createdAt.toLocaleDateString('fr-FR', {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    });
});

// Virtual pour vérifier si la publication a été modifiée
publicationSchema.virtual('estModifiee').get(function() {
    return this.dateModification !== null;
});

// Middleware pre-save
publicationSchema.pre('save', function(next) {
    if (!this.isNew) {
        this.dateModification = new Date();
    }
    next();
});

// Méthodes
publicationSchema.methods.ajouterAllergie = function(allergie) {
    if (!this.allergies.includes(allergie)) {
        this.allergies.push(allergie);
        this.dateModification = new Date();
    }
    return this;
};

publicationSchema.methods.retirerAllergie = function(allergie) {
    this.allergies = this.allergies.filter(a => a !== allergie);
    this.dateModification = new Date();
    return this;
};

publicationSchema.methods.concerneAllergie = function(allergie) {
    return this.allergies.includes(allergie);
};

module.exports = mongoose.models.Publication || mongoose.model('Publication', publicationSchema);