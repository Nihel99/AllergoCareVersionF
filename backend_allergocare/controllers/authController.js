const PersonneAllergique = require('../models/PersonneAllergique');
const Medecin = require('../models/Medecin');
const Magasin = require('../models/Magasin');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');

// Configuration du transporteur Email
const transporter = nodemailer.createTransport({
    service: 'gmail',
    host: 'smtp.gmail.com',
    port: 465,
    secure: true,
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS
    }
});

// Fonction de validation du format de patente tunisienne
function validerFormatPatente(numeroPatente) {
    const regex = /^[0-9]{7}[A-Z]\/[A-Z]\/[A-Z]\/[0-9]{3}$/;
    
    if (!regex.test(numeroPatente)) {
        return { valide: false, message: "Format de patente invalide. Exemple: 1234567X/A/M/001" };
    }
    
    const categorie = numeroPatente.split('/')[1];
    const categoriesAutorisees = ['A', 'B', 'C', 'D', 'N', 'P', 'Q', 'R'];
    
    if (!categoriesAutorisees.includes(categorie)) {
        return { valide: false, message: "Catégorie de patente non valide" };
    }
    
    return { valide: true, message: "Format valide" };
}

// --- INSCRIPTION PERSONNE ALLERGIQUE ---
exports.inscrirePersonneAllergique = async (req, res) => {
    try {
        const { nom, prenom, email, motDePasse } = req.body;
        
        // Vérifier si l'email existe déjà dans l'un des modèles
        const existeDansPersonne = await PersonneAllergique.findOne({ email });
        const existeDansMedecin = await Medecin.findOne({ email });
        const existeDansMagasin = await Magasin.findOne({ email });
        
        if (existeDansPersonne || existeDansMedecin || existeDansMagasin) {
            return res.status(400).json({ 
                succes: false, 
                message: "Email déjà utilisé." 
            });
        }

        // Génération OTP 6 chiffres
        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);
        
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        const nouvellePersonne = new PersonneAllergique({
            nom, 
            prenom, 
            email, 
            motDePasse: motDePasseHash,
            estVerifie: false,
            codeOTP,
            expirationOTP
        });

        await nouvellePersonne.save();

        // Envoi de l'email avec OTP
        await transporter.sendMail({
            from: 'AllergoCare <isramachlouch2004@gmail.com>',
            to: email,
            subject: 'Vérification de votre compte - Code OTP',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2 style="color: #00C853;">Bienvenue sur AllergoCare !</h2>
                    <p>Votre code de vérification est :</p>
                    <h1 style="color: #00C853; font-size: 32px;">${codeOTP}</h1>
                    <p>Ce code est valable 5 minutes.</p>
                </div>
            `
        });

        res.status(201).json({ 
            succes: true, 
            message: "Inscription réussie. Code de vérification envoyé par email." 
        });
        
    } catch (err) {
        console.error("Erreur inscription personne allergique:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur: " + err.message 
        });
    }
};

// --- INSCRIPTION MÉDECIN ---
exports.inscrireMedecin = async (req, res) => {
    try {
        const { nom, prenom, email, motDePasse, specialite, adresseCabinet, telephoneCabinet } = req.body;
        
        // Vérifier si l'email existe déjà
        const existeDansPersonne = await PersonneAllergique.findOne({ email });
        const existeDansMedecin = await Medecin.findOne({ email });
        const existeDansMagasin = await Magasin.findOne({ email });
        
        if (existeDansPersonne || existeDansMedecin || existeDansMagasin) {
            return res.status(400).json({ 
                succes: false, 
                message: "Email déjà utilisé." 
            });
        }

        // Génération OTP 6 chiffres
        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);
        
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        const nouveauMedecin = new Medecin({
            nom, 
            prenom, 
            email, 
            motDePasse: motDePasseHash,
            specialite,
            adresseCabinet,
            telephoneCabinet,
            estVerifie: false,
            codeOTP,
            expirationOTP
        });

        await nouveauMedecin.save();

        await transporter.sendMail({
            from: 'AllergoCare <nihelbenhamida41@gmail.com>',
            to: email,
            subject: 'Vérification de votre compte médecin - Code OTP',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2 style="color: #00C853;">Bienvenue sur AllergoCare !</h2>
                    <p>Votre code de vérification est :</p>
                    <h1 style="color: #00C853; font-size: 32px;">${codeOTP}</h1>
                    <p>Ce code est valable 5 minutes.</p>
                </div>
            `
        });

        res.status(201).json({ 
            succes: true, 
            message: "Inscription médecin réussie. Code de vérification envoyé par email." 
        });
        
    } catch (err) {
        console.error("Erreur inscription médecin:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur: " + err.message 
        });
    }
};

// --- INSCRIPTION MAGASIN ---
// --- DANS VOTRE CONTROLLER NODE.JS ---
exports.inscrireMagasin = async (req, res) => {
    try {
        const { 
            nomresponsable, // <--- Assurez-vous que Flutter envoie ce nom exact
            prenomresponsable, 
            email, 
            motDePasse, 
            nomBoutique, 
            typeMagasin, 
            numeroPatente, 
            adresseMagasin, 
            telephoneMagasin 
        } = req.body;

        // ... reste du code
        
        // Vérifier si l'email existe déjà
        const existeDansPersonne = await PersonneAllergique.findOne({ email });
        const existeDansMedecin = await Medecin.findOne({ email });
        const existeDansMagasin = await Magasin.findOne({ email });
        
        if (existeDansPersonne || existeDansMedecin || existeDansMagasin) {
            return res.status(400).json({ 
                succes: false, 
                message: "Email déjà utilisé." 
            });
        }

        // Vérifier si la patente existe déjà
        const patenteExistante = await Magasin.findOne({ numeroPatente });
        if (patenteExistante) {
            return res.status(400).json({ 
                succes: false, 
                message: "Ce numéro de patente est déjà enregistré." 
            });
        }
        
        // Valider le format de la patente
        const validation = validerFormatPatente(numeroPatente);
        if (!validation.valide) {
            return res.status(400).json({ 
                succes: false, 
                message: validation.message 
            });
        }

        // Génération OTP 6 chiffres
        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);
        
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        const nouveauMagasin = new Magasin({
            nomresponsable, 
            prenomresponsable, 
            email, 
            motDePasse: motDePasseHash,
            nomBoutique,
            typeMagasin,
            numeroPatente,
            adresseMagasin,
            telephoneMagasin,
            estVerifie: false,
            codeOTP,
            expirationOTP
        });

        await nouveauMagasin.save();

        await transporter.sendMail({
            from: 'AllergoCare <isramachlouch2004@gmail.com>',
            to: email,
            subject: 'Vérification de votre compte magasin - Code OTP',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2 style="color: #00C853;">Bienvenue sur AllergoCare !</h2>
                    <p>Votre code de vérification est :</p>
                    <h1 style="color: #00C853; font-size: 32px;">${codeOTP}</h1>
                    <p>Ce code est valable 5 minutes.</p>
                </div>
            `
        });

        res.status(201).json({ 
            succes: true, 
            message: "Inscription magasin réussie. Code de vérification envoyé par email." 
        });
        
    } catch (err) {
        console.error("Erreur inscription magasin:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur: " + err.message 
        });
    }
};

// --- VÉRIFICATION OTP (pour tous les types) ---
exports.verifierOTP = async (req, res) => {
    try {
        const { email, codeOTP, type } = req.body;
        
        let utilisateur;
        
        // Chercher dans le bon modèle selon le type
        if (type === 'personneAllergique') {
            utilisateur = await PersonneAllergique.findOne({ email });
        } else if (type === 'medecin') {
            utilisateur = await Medecin.findOne({ email });
        } else if (type === 'magasin') {
            utilisateur = await Magasin.findOne({ email });
        } else {
            return res.status(400).json({ 
                succes: false, 
                message: "Type d'utilisateur invalide." 
            });
        }

        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Utilisateur non trouvé." 
            });
        }

        if (utilisateur.estVerifie) {
            return res.status(400).json({ 
                succes: false, 
                message: "Compte déjà vérifié." 
            });
        }

        if (!utilisateur.codeOTP || !utilisateur.expirationOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Aucun code de vérification trouvé." 
            });
        }

        if (new Date() > utilisateur.expirationOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code expiré. Demandez un nouveau code." 
            });
        }

        if (utilisateur.codeOTP !== codeOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code incorrect." 
            });
        }

        utilisateur.estVerifie = true;
        utilisateur.codeOTP = undefined;
        utilisateur.expirationOTP = undefined;
        await utilisateur.save();

        // Générer token JWT
        const token = jwt.sign(
            { id: utilisateur._id, type: type }, 
            process.env.JWT_SECRET || 'VOTRE_CLE_SECRETE', 
            { expiresIn: '24h' }
        );

        res.status(200).json({ 
            succes: true, 
            message: "Compte vérifié avec succès !",
            token,
            type: type,
            utilisateur: {
                id: utilisateur._id,
                nom: utilisateur.nom,
                prenom: utilisateur.prenom,
                email: utilisateur.email
            }
        });
        
    } catch (err) {
        console.error("Erreur vérification OTP:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- CONNEXION (détection automatique du type) ---
exports.connexion = async (req, res) => {
    try {
        const { email, motDePasse } = req.body;
        
        // Chercher dans chaque modèle
        let utilisateur = await PersonneAllergique.findOne({ email });
        let type = 'personneAllergique';
        
        if (!utilisateur) {
            utilisateur = await Medecin.findOne({ email });
            type = 'medecin';
        }
        
        if (!utilisateur) {
            utilisateur = await Magasin.findOne({ email });
            type = 'magasin';
        }
        
        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Email ou mot de passe incorrect." 
            });
        }
        
        if (!utilisateur.estVerifie) {
            return res.status(403).json({ 
                succes: false, 
                message: "Compte non vérifié. Vérifiez votre email." 
            });
        }

        const motDePasseValide = await bcrypt.compare(motDePasse, utilisateur.motDePasse);
        if (!motDePasseValide) {
            return res.status(400).json({ 
                succes: false, 
                message: "Email ou mot de passe incorrect." 
            });
        }

        const token = jwt.sign(
            { id: utilisateur._id, type: type }, 
            process.env.JWT_SECRET || 'VOTRE_CLE_SECRETE', 
            { expiresIn: '24h' }
        );
        
        // Préparer les données selon le type
        const donneesUtilisateur = {
            id: utilisateur._id,
            nom: utilisateur.nom,
            prenom: utilisateur.prenom,
            email: utilisateur.email,
            type: type
        };
        
        if (type === 'medecin') {
            donneesUtilisateur.specialite = utilisateur.specialite;
            donneesUtilisateur.adresseCabinet = utilisateur.adresseCabinet;
            donneesUtilisateur.telephoneCabinet = utilisateur.telephoneCabinet;
        } else if (type === 'magasin') {
            donneesUtilisateur.typeMagasin = utilisateur.typeMagasin;
            donneesUtilisateur.numeroPatente = utilisateur.numeroPatente;
            donneesUtilisateur.adresseMagasin = utilisateur.adresseMagasin;
            donneesUtilisateur.telephoneMagasin = utilisateur.telephoneMagasin;
            donneesUtilisateur.nomBoutique = utilisateur.nomBoutique;
        } else {
            donneesUtilisateur.allergies = utilisateur.allergies;
        }
        
        res.status(200).json({ 
            succes: true, 
            token, 
            type,
            utilisateur: donneesUtilisateur 
        });
        
    } catch (err) {
        console.error("Erreur connexion:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- METTRE À JOUR ALLERGIES (pour personne allergique) ---
exports.mettreAJourAllergies = async (req, res) => {
    try {
        const { email, allergies } = req.body;
        
        const personne = await PersonneAllergique.findOneAndUpdate(
            { email: email },
            { $set: { allergies: allergies } },
            { new: true }
        );

        if (!personne) {
            return res.status(404).json({ 
                succes: false, 
                message: "Personne non trouvée." 
            });
        }

        res.status(200).json({ 
            succes: true, 
            message: "Allergies enregistrées avec succès !" 
        });
    } catch (err) {
        console.error("Erreur mise à jour allergies:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur : " + err.message 
        });
    }
};

// --- MOT DE PASSE OUBLIÉ ---
exports.motDePasseOublie = async (req, res) => {
    try {
        const { email } = req.body;
        
        // Chercher dans chaque modèle
        let utilisateur = await PersonneAllergique.findOne({ email });
        let type = 'personneAllergique';
        
        if (!utilisateur) {
            utilisateur = await Medecin.findOne({ email });
            type = 'medecin';
        }
        
        if (!utilisateur) {
            utilisateur = await Magasin.findOne({ email });
            type = 'magasin';
        }
        
        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Aucun compte associé à cet email." 
            });
        }

        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        utilisateur.codeOTP = codeOTP;
        utilisateur.expirationOTP = expirationOTP;
        await utilisateur.save();

        await transporter.sendMail({
            from: 'AllergoCare <nihelbenhamida41@gmail.com>',
            to: email,
            subject: 'Réinitialisation de mot de passe - Code OTP',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2 style="color: #00C853;">Réinitialisation de mot de passe</h2>
                    <p>Votre code de vérification est :</p>
                    <h1 style="color: #00C853; font-size: 48px;">${codeOTP}</h1>
                    <p>Ce code est valable 5 minutes.</p>
                </div>
            `
        });

        res.status(200).json({ 
            succes: true, 
            message: "Code de réinitialisation envoyé à votre email.",
            type: type
        });
        
    } catch (err) {
        console.error("Erreur mot de passe oublié:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- VÉRIFIER CODE RÉINITIALISATION ---
exports.verifierCodeReinitialisation = async (req, res) => {
    try {
        const { email, codeOTP } = req.body;
        
        // Chercher dans chaque modèle
        let utilisateur = await PersonneAllergique.findOne({ email });
        
        if (!utilisateur) {
            utilisateur = await Medecin.findOne({ email });
        }
        
        if (!utilisateur) {
            utilisateur = await Magasin.findOne({ email });
        }

        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Utilisateur non trouvé." 
            });
        }

        if (!utilisateur.codeOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Aucun code de vérification trouvé." 
            });
        }

        if (new Date() > utilisateur.expirationOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code expiré. Demandez un nouveau code." 
            });
        }

        if (utilisateur.codeOTP !== codeOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code incorrect." 
            });
        }

        res.status(200).json({ 
            succes: true, 
            message: "Code valide."
        });
        
    } catch (err) {
        console.error("Erreur vérification code:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- RÉINITIALISER MOT DE PASSE ---
exports.reinitialiserMotDePasse = async (req, res) => {
    try {
        const { email, codeOTP, nouveauMotDePasse } = req.body;
        
        // Chercher dans chaque modèle
        let utilisateur = await PersonneAllergique.findOne({ email });
        
        if (!utilisateur) {
            utilisateur = await Medecin.findOne({ email });
        }
        
        if (!utilisateur) {
            utilisateur = await Magasin.findOne({ email });
        }

        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Utilisateur non trouvé." 
            });
        }

        if (!utilisateur.codeOTP || utilisateur.codeOTP !== codeOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code invalide. Veuillez recommencer." 
            });
        }

        if (new Date() > utilisateur.expirationOTP) {
            return res.status(400).json({ 
                succes: false, 
                message: "Code expiré. Veuillez recommencer." 
            });
        }

        const salt = await bcrypt.genSalt(10);
        const motDePasseHash = await bcrypt.hash(nouveauMotDePasse, salt);

        utilisateur.motDePasse = motDePasseHash;
        utilisateur.codeOTP = undefined;
        utilisateur.expirationOTP = undefined;
        await utilisateur.save();

        res.status(200).json({ 
            succes: true, 
            message: "Mot de passe réinitialisé avec succès." 
        });
        
    } catch (err) {
        console.error("Erreur réinitialisation:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- RENVOYER OTP ---
exports.renvoyerOTP = async (req, res) => {
    try {
        const { email, type } = req.body;
        
        let utilisateur;
        
        if (type === 'personneAllergique') {
            utilisateur = await PersonneAllergique.findOne({ email });
        } else if (type === 'medecin') {
            utilisateur = await Medecin.findOne({ email });
        } else if (type === 'magasin') {
            utilisateur = await Magasin.findOne({ email });
        }
        
        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Utilisateur non trouvé." 
            });
        }
        
        if (utilisateur.estVerifie) {
            return res.status(400).json({ 
                succes: false, 
                message: "Compte déjà vérifié." 
            });
        }
        
        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);
        
        utilisateur.codeOTP = codeOTP;
        utilisateur.expirationOTP = expirationOTP;
        await utilisateur.save();
        
        await transporter.sendMail({
            from: 'AllergoCare <nihelbenhamida41@gmail.com>',
            to: email,
            subject: 'Nouveau code de vérification',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2 style="color: #00C853;">Nouveau code de vérification</h2>
                    <p>Votre nouveau code est :</p>
                    <h1 style="color: #00C853; font-size: 32px;">${codeOTP}</h1>
                    <p>Ce code est valable 5 minutes.</p>
                </div>
            `
        });
        
        res.status(200).json({ 
            succes: true, 
            message: "Nouveau code envoyé." 
        });
        
    } catch (err) {
        console.error("Erreur renvoi OTP:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};