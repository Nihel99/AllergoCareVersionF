const mongoose = require('mongoose');

const commandeSchema = new mongoose.Schema({
    produitId: { type: mongoose.Schema.Types.ObjectId, ref: 'Produit', required: true },
    magasinId: { type: mongoose.Schema.Types.ObjectId, ref: 'Magasin', required: true },
    utilisateurId: { type: mongoose.Schema.Types.ObjectId, ref: 'PersonneAllergique' },
    quantite: { type: Number, required: true, min: 1 },
    adresseLivraison: { type: String, required: true },
    prixUnitaire: { type: Number, required: true },
    prixTotal: { type: Number, required: true },
    dateCommande: { type: Date, required: true },
    statut: { type: String, enum: ['en_attente', 'en_cours', 'terminee', 'annulee'], default: 'en_attente' },
    createdAt: { type: Date, default: Date.now }
});

module.exports = mongoose.model('Commande', commandeSchema);
