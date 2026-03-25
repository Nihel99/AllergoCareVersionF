const Medecin = require('../models/Medecin');
const fs = require('fs');
const path = require('path');

// --- RÉCUPÉRER PROFIL MÉDECIN ---
exports.getProfilMedecin = async (req, res) => {
    try {
        const { email } = req.params;
        
        const medecin = await Medecin.findOne({ email })
            .select('-motDePasse -codeOTP -expirationOTP');

        if (!medecin) {
            return res.status(404).json({
                succes: false,
                message: "Médecin non trouvé"
            });
        }

        res.status(200).json({
            succes: true,
            medecin
        });

    } catch (err) {
        console.error("Erreur récupération profil médecin:", err);
        res.status(500).json({
            succes: false,
            message: "Erreur serveur"
        });
    }
};

// --- METTRE À JOUR PROFIL MÉDECIN ---
exports.mettreAJourProfilMedecin = async (req, res) => {
    try {
        const { email } = req.params;
        const { telephoneCabinet, adresseCabinet } = req.body;

        // Validation du téléphone (8 chiffres)
        if (telephoneCabinet && !/^\d{8}$/.test(telephoneCabinet)) {
            return res.status(400).json({
                succes: false,
                message: "Le téléphone doit contenir exactement 8 chiffres"
            });
        }

        // Validation de l'adresse (lien Google Maps)
        if (adresseCabinet) {
            const isValidMapLink = adresseCabinet.startsWith('https://maps.app.goo.gl/') || 
                                   adresseCabinet.startsWith('https://www.google.com/maps/') ||
                                   adresseCabinet.startsWith('http://maps.google.com/') ||
                                   adresseCabinet.startsWith('https://goo.gl/maps/');
            
            if (!isValidMapLink) {
                return res.status(400).json({
                    succes: false,
                    message: "L'adresse doit être un lien de partage Google Maps valide"
                });
            }
        }

        const updateData = {};
        if (telephoneCabinet) updateData.telephoneCabinet = telephoneCabinet;
        if (adresseCabinet) updateData.adresseCabinet = adresseCabinet;

        const medecin = await Medecin.findOneAndUpdate(
            { email },
            { $set: updateData },
            { new: true }
        ).select('-motDePasse -codeOTP -expirationOTP');

        if (!medecin) {
            return res.status(404).json({
                succes: false,
                message: "Médecin non trouvé"
            });
        }

        res.status(200).json({
            succes: true,
            message: "Profil mis à jour avec succès",
            medecin
        });

    } catch (err) {
        console.error("Erreur mise à jour profil médecin:", err);
        res.status(500).json({
            succes: false,
            message: "Erreur serveur"
        });
    }
};

// --- UPLOAD PHOTO DE PROFIL (NOUVEAU) ---
exports.uploadPhotoProfil = async (req, res) => {
    try {
        const { email } = req.params;
        
        if (!req.file) {
            return res.status(400).json({
                succes: false,
                message: "Aucune photo fournie"
            });
        }

        const photoUrl = `/images/profils/${req.file.filename}`;

        const medecin = await Medecin.findOneAndUpdate(
            { email },
            { $set: { photoUrl } },
            { new: true }
        ).select('-motDePasse -codeOTP -expirationOTP');

        if (!medecin) {
            // Supprimer le fichier si médecin non trouvé
            fs.unlinkSync(path.join(__dirname, '..', 'images/profils', req.file.filename));
            return res.status(404).json({
                succes: false,
                message: "Médecin non trouvé"
            });
        }

        res.status(200).json({
            succes: true,
            message: "Photo de profil mise à jour avec succès",
            photoUrl
        });

    } catch (err) {
        console.error("Erreur upload photo:", err);
        if (req.file) {
            try {
                fs.unlinkSync(path.join(__dirname, '..', 'images/profils', req.file.filename));
            } catch (e) {}
        }
        res.status(500).json({
            succes: false,
            message: "Erreur serveur"
        });
    }
};