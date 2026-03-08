const mongoose = require('mongoose');

const recetteSchema = new mongoose.Schema({
    titre: { type: String, required: true },
    imageUrl: { type: String },
    auteurEmail: { type: String, required: true },
    ingredients: [{ type: String }],
    etapes: [{ type: String }],
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.models.Recette || mongoose.model('Recette', recetteSchema);