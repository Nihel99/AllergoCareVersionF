const User = require('../models/User');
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
        user: 'nihelbenhamida41@gmail.com',
        pass: 'ordu gddm kpkm mgmm' 
    }
});

// --- INSCRIPTION (Envoie un code à 6 chiffres) ---
exports.register = async (req, res) => {
    try {
        const { nom, prenom, email, password, role, specialite, nomBoutique } = req.body;
        const existingUser = await User.findOne({ email });
        if (existingUser) return res.status(400).json({ success: false, message: "Email déjà utilisé." });

        // Génération OTP 6 chiffres
        const otp = Math.floor(100000 + Math.random() * 900000).toString();
        const hashedPassword = await bcrypt.hash(password, 10);

        const newUser = new User({
            nom, prenom, email, password: hashedPassword, role, specialite, nomBoutique, isVerified: false
        });

        await newUser.save();
        await transporter.sendMail({
            from: 'AllergoCare <nihelbenhamida41@gmail.com>',
            to: email,
            subject: 'Vérification de votre compte - Code OTP',
            text: `Votre code de vérification est : ${otp}`
        });

        res.status(201).json({ success: true, message: "Utilisateur créé. Code envoyé." });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// --- VÉRIFICATION DU COMPTE (OTP 6 chiffres) ---
exports.verifyOTP = async (req, res) => {
    try {
        const { email, otp } = req.body;
        const user = await User.findOne({ email });

        if (!user) return res.status(404).json({ success: false, message: "Utilisateur non trouvé." });

        // Simulation de validation (pour la version réelle, stockez l'OTP en DB)
        if (otp && otp.length === 6) {
            user.isVerified = true;
            await user.save();
            res.status(200).json({ success: true, message: "Compte vérifié !" });
        } else {
            res.status(400).json({ success: false, message: "Code invalide." });
        }
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// --- CONNEXION ---
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;
        const user = await User.findOne({ email });
        
        if (!user) return res.status(404).json({ success: false, message: "Identifiants incorrects." });
        if (!user.isVerified) return res.status(403).json({ success: false, message: "Compte non vérifié." });

        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) return res.status(400).json({ success: false, message: "Identifiants incorrects." });

        const token = jwt.sign({ id: user._id, role: user.role }, 'VOTRE_CLE_SECRETE', { expiresIn: '24h' });
        res.status(200).json({ success: true, token, user: { id: user._id, role: user.role, nom: user.nom } });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

// --- MOT DE PASSE OUBLIÉ (Envoie un code à 8 caractères) ---
exports.forgotPassword = async (req, res) => {
    try {
        const { email } = req.body;
        const user = await User.findOne({ email });

        if (!user) return res.status(404).json({ success: false, message: "Aucun compte associé." });

        const tempPassword = Math.random().toString(36).slice(-8);
        const salt = await bcrypt.genSalt(10);
        user.password = await bcrypt.hash(tempPassword, salt);
        await user.save();

        await transporter.sendMail({
            from: 'AllergoCare <nihelbenhamida41@gmail.com>',
            to: email,
            subject: 'Réinitialisation de mot de passe',
            html: `<h3>Mot de passe temporaire : ${tempPassword}</h3>`
        });

        res.status(200).json({ success: true, message: "Email envoyé !" });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};
exports.updateAllergies = async (req, res) => {
    try {
        const { email, allergies } = req.body;
        const user = await User.findOneAndUpdate(
            { email: email },
            { $set: { allergies: allergies } },
            { new: true }
        );

        if (!user) {
            return res.status(404).json({ success: false, message: "Utilisateur non trouvé." });
        }

        res.status(200).json({ success: true, message: "Allergies enregistrées avec succès !" });
    } catch (err) {
        res.status(500).json({ success: false, message: "Erreur serveur : " + err.message });
    }
};