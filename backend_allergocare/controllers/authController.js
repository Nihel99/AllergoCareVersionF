const PersonneAllergique = require('../models/PersonneAllergique');
const Medecin = require('../models/Medecin');
const Magasin = require('../models/Magasin');
const Admin = require('../models/Admin');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');
const fs = require('fs');
const path = require('path');
const medecinVerificationService = require('../services/medecinVerificationService');

// --- CONFIGURATION EMAIL ---
const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS
    }
});

// --- FONCTIONS UTILITAIRES ---
const genererOTP = () => Math.floor(100000 + Math.random() * 900000).toString();

// ✅ FONCTION DE VALIDATION D'EMAIL (GMAIL + TUNISIENS)
const validerEmail = (email) => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) return false;
    
    const domaine = email.split('@')[1];
    
    if (domaine === 'gmail.com') return true;
    
    const domainesTunisiens = [
        'topnet.tn', 'planet.tn', 'hexabyte.tn', '3s.tn', 'tunet.tn',
        'gnet.tn', 'francetelecom.tn', 'orange.tn', 'tunisietelecom.tn',
        'gmail.tn', 'outlook.tn', 'hotmail.tn', 'yahoo.tn', 'live.tn'
    ];
    
    return domainesTunisiens.includes(domaine);
};

// ✅ FONCTION D'ENVOI D'EMAIL GÉNÉRIQUE
const envoyerEmail = async (email, prenom, codeOTP) => {
    try {
        await transporter.sendMail({
            from: `AllergoCare <${process.env.EMAIL_USER}>`,
            to: email,
            subject: "🔐 Code de vérification AllergoCare",
            html: `
            <div style="font-family:Arial;padding:20px;max-width:600px;margin:0 auto;">
                <div style="background:linear-gradient(135deg,#4CAF86,#50A5D5);padding:30px;text-align:center;border-radius:10px 10px 0 0;">
                    <h1 style="color:white;margin:0;">AllergoCare</h1>
                </div>
                <div style="background:#f9f9f9;padding:30px;border-radius:0 0 10px 10px;">
                    <h2 style="color:#333;">Bonjour ${prenom}</h2>
                    <p style="font-size:16px;color:#555;">Votre code de vérification est :</p>
                    <div style="background:white;padding:20px;text-align:center;border-radius:10px;margin:20px 0;">
                        <h1 style="font-size:48px;color:#4CAF86;letter-spacing:10px;margin:0;">${codeOTP}</h1>
                    </div>
                    <p style="color:#777;">Ce code expire dans 5 minutes.</p>
                </div>
            </div>
            `
        });
        return true;
    } catch (error) {
        console.log(`⚠️ Erreur envoi email à ${email}:`, error.message);
        return false;
    }
};

// ✅ EMAIL PERSONNALISÉ POUR MÉDECIN AVEC VÉRIFICATION
const envoyerEmailMedecin = async (email, nom, prenom, codeOTP, verification) => {
    let sujet = "";
    let contenuSpecial = "";

    if (verification.existe && verification.emailCorrespond) {
        sujet = "✅ Inscription pré-validée - AllergoCare";
        contenuSpecial = `
            <div style="background: #e8f5e9; border-left: 4px solid #4CAF86; padding: 15px; margin: 20px 0;">
                <p style="color: #2e7d32; margin: 0;">
                    ✅ <strong>Félicitations !</strong> Toutes vos informations correspondent exactement à l'annuaire officiel des médecins tunisiens.
                </p>
            </div>
            <p style="color: #555;">Votre compte a été pré-validé. Notre équipe administrative effectuera une dernière vérification rapide avant l'activation définitive.</p>
        `;
    } else if (verification.niveau === "partiel") {
        sujet = "⚠️ Information importante - AllergoCare";
        contenuSpecial = `
            <div style="background: #fff3e0; border-left: 4px solid #F9A826; padding: 15px; margin: 20px 0;">
                <p style="color: #e65100; margin: 0;">
                    ⚠️ <strong>Attention : Email non correspondant</strong>
                </p>
                <p style="color: #e65100; margin: 10px 0 0 0;">
                    Vos informations existent dans l'annuaire, mais l'email fourni ne correspond pas.
                </p>
                <p style="color: #e65100; margin: 10px 0 0 0;">
                    📧 Email attendu: <strong>${verification.details?.email || 'Non disponible'}</strong>
                </p>
            </div>
            <p style="color: #555;">${verification.suggestion || "Veuillez vérifier votre email ou contacter notre support."}</p>
        `;
    } else if (verification.niveau === "email_seul") {
        sujet = "📋 Inscription en attente - AllergoCare";
        contenuSpecial = `
            <div style="background: #ffe0e0; border-left: 4px solid #f44336; padding: 15px; margin: 20px 0;">
                <p style="color: #c62828; margin: 0;">
                    ❌ <strong>Email non reconnu</strong>
                </p>
                <p style="color: #c62828; margin: 10px 0 0 0;">
                    Cet email est associé à un autre médecin dans l'annuaire.
                </p>
            </div>
            <p style="color: #555;">${verification.suggestion || "Veuillez contacter notre support."}</p>
        `;
    } else {
        sujet = "📋 Inscription en attente de vérification - AllergoCare";
        contenuSpecial = `
            <div style="background: #f5f5f5; border-left: 4px solid #9e9e9e; padding: 15px; margin: 20px 0;">
                <p style="color: #555; margin: 0;">
                    📋 <strong>Vérification administrative requise</strong>
                </p>
                <p style="color: #555; margin: 10px 0 0 0;">
                    Vos informations n'ont pas été trouvées dans l'annuaire officiel.
                </p>
            </div>
            <p style="color: #555;">Vous recevrez une notification dès que votre compte sera validé.</p>
        `;
    }

    const html = `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto;">
            <div style="background: linear-gradient(135deg, #50A5D5, #4CAF86); padding: 30px; text-align: center;">
                <h1 style="color: white;">AllergoCare</h1>
                <p style="color: white;">Plateforme médicale de confiance</p>
            </div>
            <div style="background: #f9f9f9; padding: 30px;">
                <h2>Bonjour Dr. ${nom} ${prenom},</h2>
                ${contenuSpecial}
                <div style="background: white; padding: 20px; text-align: center;">
                    <p>Votre code de vérification :</p>
                    <h1 style="font-size: 48px; color: #50A5D5;">${codeOTP}</h1>
                    <p>Ce code expire dans 5 minutes</p>
                </div>
                <p style="color: #777; text-align: center;">Cet email est un message automatique.</p>
            </div>
        </div>
    `;

    await transporter.sendMail({
        from: 'AllergoCare <isramachlouch2004@gmail.com>',
        to: email,
        subject: sujet,
        html: html
    });
};

// --- INSCRIPTION PERSONNE ALLERGIQUE ---
exports.inscrirePersonneAllergique = async (req, res) => {
    try {
        const { nom, prenom, email, motDePasse } = req.body;
        
        if (!nom || !prenom || !email || !motDePasse) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Tous les champs sont obligatoires" 
            });
        }

        if (!validerEmail(email)) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Email invalide. Utilisez Gmail ou un email tunisien (.tn)" 
            });
        }

        const existe = await PersonneAllergique.findOne({ email }) ||
                       await Medecin.findOne({ email }) ||
                       await Magasin.findOne({ email }) ||
                       await Admin.findOne({ email });

        if (existe) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Cet email est déjà utilisé" 
            });
        }

        const codeOTP = genererOTP();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);

        const emailEnvoye = await envoyerEmail(email, prenom, codeOTP);
        if (!emailEnvoye) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Impossible d'envoyer l'email. Vérifiez votre adresse." 
            });
        }

        const nouvellePersonne = new PersonneAllergique({
            nom, prenom, email, motDePasse: motDePasseHash,
            estVerifie: false, codeOTP, expirationOTP
        });

        await nouvellePersonne.save();

        res.status(201).json({ 
            succes: true, 
            message: "✅ Inscription réussie ! Un code de vérification a été envoyé à votre adresse email." 
        });
        
    } catch (err) {
        console.error("❌ Erreur inscription:", err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- INSCRIPTION MÉDECIN ---
exports.inscrireMedecin = async (req, res) => {
    try {
        const { nom, prenom, email, motDePasse, specialite, adresseCabinet, telephoneCabinet } = req.body;
        
        if (!nom || !prenom || !email || !motDePasse || !specialite || !adresseCabinet || !telephoneCabinet) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Tous les champs sont obligatoires" 
            });
        }

        if (!validerEmail(email)) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Email invalide. Utilisez Gmail ou un email tunisien (.tn)" 
            });
        }

        if (!/^\d{8}$/.test(telephoneCabinet)) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Le téléphone doit contenir exactement 8 chiffres" 
            });
        }

        const isValidMapLink = adresseCabinet.startsWith('https://maps.app.goo.gl/') || 
                              adresseCabinet.startsWith('https://www.google.com/maps/') ||
                              adresseCabinet.startsWith('http://maps.google.com/') ||
                              adresseCabinet.startsWith('https://goo.gl/maps/');
        
        if (!isValidMapLink) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ L'adresse doit être un lien de partage Google Maps valide" 
            });
        }

        const existe = await PersonneAllergique.findOne({ email }) ||
                       await Medecin.findOne({ email }) ||
                       await Magasin.findOne({ email }) ||
                       await Admin.findOne({ email });

        if (existe) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Cet email est déjà utilisé" 
            });
        }

        const verification = medecinVerificationService.verifierMedecinComplet(
            nom, prenom, specialite, email
        );
        
        console.log("📋 Résultat vérification médecin:", verification);

        const verificationResult = {
            existeDansAnnuaire: verification.existe,
            niveau: verification.niveau || 'aucun',
            messageVerification: verification.message,
            detailsAnnuaire: verification.details || null,
            emailCorrespond: verification.emailCorrespond || false,
            suggestion: verification.suggestion || null
        };

        const codeOTP = genererOTP();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);

        await envoyerEmailMedecin(email, nom, prenom, codeOTP, verification);

        const nouveauMedecin = new Medecin({
            nom, prenom, email, motDePasse: motDePasseHash,
            specialite, adresseCabinet, telephoneCabinet,
            estVerifie: false,
            estAccepte: false,
            statut: 'en_attente',
            codeOTP, expirationOTP,
            verificationAnnuaire: verificationResult
        });

        await nouveauMedecin.save();

        let messageReponse = "";
        if (verification.existe && verification.emailCorrespond) {
            messageReponse = "✅ Inscription réussie ! Toutes vos informations correspondent à l'annuaire officiel. En attente d'approbation finale.";
        } else if (verification.niveau === "partiel") {
            messageReponse = "⚠️ Inscription réussie mais attention : l'email ne correspond pas à l'annuaire officiel. Un administrateur examinera votre dossier.";
        } else if (verification.niveau === "email_seul") {
            messageReponse = "⚠️ Inscription réussie mais cet email est associé à un autre médecin dans l'annuaire. Un administrateur examinera votre dossier.";
        } else {
            messageReponse = "📋 Inscription réussie. Votre compte nécessite une vérification administrative avant validation.";
        }

        res.status(201).json({ 
            succes: true, 
            message: messageReponse,
            verification: verificationResult,
            email: email
        });
        
    } catch (err) {
        console.error("❌ Erreur inscription médecin:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- INSCRIPTION MAGASIN (CORRIGÉ) ---
exports.inscrireMagasin = async (req, res) => {
    try {
        console.log("📦 Corps reçu (req.body):", req.body);
        console.log("📁 Fichier reçu (req.file):", req.file);
        
        const { 
            nomresponsable, 
            prenomresponsable, 
            email, 
            motDePasse, 
            nomMagasin, 
            adresseMapUrl, 
            telephoneMagasin, 
            emailMagasin 
        } = req.body;

        // Vérifier les champs obligatoires
        if (!nomresponsable || !prenomresponsable || !email || !motDePasse || !nomMagasin || !adresseMapUrl || !telephoneMagasin) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Tous les champs sont obligatoires" 
            });
        }

        // Vérifier la photo
        if (!req.file) {
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Photo de la carte fiscale requise" 
            });
        }

        // Validation email
        if (!validerEmail(email)) {
            if (req.file) fs.unlinkSync(req.file.path);
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Email invalide. Utilisez Gmail ou un email tunisien (.tn)" 
            });
        }

        // Validation téléphone
        if (!/^\d{8}$/.test(telephoneMagasin)) {
            if (req.file) fs.unlinkSync(req.file.path);
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Le téléphone doit contenir 8 chiffres" 
            });
        }

        // Validation URL
        if (!adresseMapUrl.startsWith('http')) {
            if (req.file) fs.unlinkSync(req.file.path);
            return res.status(400).json({ 
                succes: false, 
                message: "❌ L'URL doit commencer par http ou https" 
            });
        }

        // Vérification email unique
        const existe = await PersonneAllergique.findOne({ email }) ||
                       await Medecin.findOne({ email }) ||
                       await Magasin.findOne({ email }) ||
                       await Admin.findOne({ email });

        if (existe) {
            if (req.file) fs.unlinkSync(req.file.path);
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Cet email est déjà utilisé" 
            });
        }

        // Génération OTP
        const codeOTP = genererOTP();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);
        const motDePasseHash = await bcrypt.hash(motDePasse, 10);

        // Envoi email
        const emailEnvoye = await envoyerEmail(email, prenomresponsable, codeOTP);
        if (!emailEnvoye) {
            if (req.file) fs.unlinkSync(req.file.path);
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Impossible d'envoyer l'email. Vérifiez votre adresse." 
            });
        }

        // Création du magasin
        const photoPath = `/uploads/cartes_fiscales/${req.file.filename}`;
        
        const nouveauMagasin = new Magasin({
            nomresponsable,
            prenomresponsable,
            email,
            motDePasse: motDePasseHash,
            nomMagasin,
            adresseMapUrl,
            telephoneMagasin,
            emailMagasin: emailMagasin || email,
            photoCarteFiscale: photoPath,
            estVerifie: false,
            codeOTP,
            expirationOTP
        });

        await nouveauMagasin.save();
        console.log("✅ Magasin enregistré avec succès:", nouveauMagasin._id);

        res.status(201).json({ 
            succes: true, 
            message: "✅ Inscription magasin réussie ! Un code de vérification a été envoyé à votre adresse email." 
        });
        
    } catch (err) {
        console.error("❌ Erreur inscription magasin:", err);
        if (req.file) {
            try {
                fs.unlinkSync(req.file.path);
            } catch (e) {}
        }
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur: " + err.message 
        });
    }
};

// --- VÉRIFICATION OTP ---
exports.verifierOTP = async (req, res) => {
    try {
        const { email, codeOTP, type } = req.body;

        let utilisateur;
        if (type === 'personneAllergique') utilisateur = await PersonneAllergique.findOne({ email });
        else if (type === 'medecin') utilisateur = await Medecin.findOne({ email });
        else if (type === 'magasin') utilisateur = await Magasin.findOne({ email });
        else return res.status(400).json({ succes: false, message: "Type invalide" });

        if (!utilisateur) return res.status(404).json({ succes: false, message: "Utilisateur non trouvé" });

        if (utilisateur.estVerifie) {
            const token = jwt.sign({ id: utilisateur._id, type }, process.env.JWT_SECRET || 'CLE_SECRETE', { expiresIn: '24h' });
            return res.status(200).json({ succes: true, message: "Compte déjà vérifié", token });
        }

        if (!utilisateur.codeOTP || !utilisateur.expirationOTP) 
            return res.status(400).json({ succes: false, message: "Aucun code OTP trouvé" });
        
        if (new Date() > utilisateur.expirationOTP) 
            return res.status(400).json({ succes: false, message: "Code expiré" });
        
        if (utilisateur.codeOTP !== codeOTP) 
            return res.status(400).json({ succes: false, message: "Code incorrect" });

        utilisateur.estVerifie = true;
        utilisateur.codeOTP = undefined;
        utilisateur.expirationOTP = undefined;
        await utilisateur.save();

        const token = jwt.sign({ id: utilisateur._id, type }, process.env.JWT_SECRET || 'CLE_SECRETE', { expiresIn: '24h' });
        res.status(200).json({ succes: true, message: "Compte vérifié avec succès", token });
        
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- RENVOI OTP ---
exports.renvoyerOTP = async (req, res) => {
    try {
        const { email, type } = req.body;
        if (!email) return res.status(400).json({ succes: false, message: "Email requis" });

        let utilisateur;
        if (type === 'personneAllergique') utilisateur = await PersonneAllergique.findOne({ email });
        else if (type === 'medecin') utilisateur = await Medecin.findOne({ email });
        else if (type === 'magasin') utilisateur = await Magasin.findOne({ email });
        else return res.status(400).json({ succes: false, message: "Type invalide" });

        if (!utilisateur) return res.status(404).json({ succes: false, message: "Utilisateur non trouvé" });

        const codeOTP = genererOTP();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        utilisateur.codeOTP = codeOTP;
        utilisateur.expirationOTP = expirationOTP;
        await utilisateur.save();

        const prenom = utilisateur.prenom || utilisateur.prenomresponsable;
        const emailEnvoye = await envoyerEmail(utilisateur.email, prenom, codeOTP);
        
        if (!emailEnvoye) {
            utilisateur.codeOTP = undefined;
            utilisateur.expirationOTP = undefined;
            await utilisateur.save();
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Impossible d'envoyer l'email. Adresse invalide." 
            });
        }

        res.json({ succes: true, message: "Nouveau code envoyé" });
        
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- CONNEXION ---
exports.connexion = async (req, res) => {
    try {
        const { email, motDePasse } = req.body;

        let utilisateur = await PersonneAllergique.findOne({ email });
        let type = 'personneAllergique';
        if (!utilisateur) { utilisateur = await Medecin.findOne({ email }); type = 'medecin'; }
        if (!utilisateur) { utilisateur = await Magasin.findOne({ email }); type = 'magasin'; }
        if (!utilisateur) return res.status(404).json({ succes: false, message: "Email ou mot de passe incorrect" });

        if (!utilisateur.estVerifie) return res.status(403).json({ succes: false, message: "Compte non vérifié" });

        const motDePasseValide = await bcrypt.compare(motDePasse, utilisateur.motDePasse);
        if (!motDePasseValide) return res.status(400).json({ succes: false, message: "Email ou mot de passe incorrect" });

        const token = jwt.sign({ id: utilisateur._id, type }, process.env.JWT_SECRET || 'CLE_SECRETE', { expiresIn: '24h' });

        const donneesUtilisateur = {
            id: utilisateur._id,
            email: utilisateur.email,
            type: type
        };

        if (type === 'personneAllergique') {
            donneesUtilisateur.nom = utilisateur.nom;
            donneesUtilisateur.prenom = utilisateur.prenom;
            donneesUtilisateur.allergies = utilisateur.allergies;
        } else if (type === 'medecin') {
            donneesUtilisateur.nom = utilisateur.nom;
            donneesUtilisateur.prenom = utilisateur.prenom;
            donneesUtilisateur.specialite = utilisateur.specialite;
            donneesUtilisateur.adresseCabinet = utilisateur.adresseCabinet;
            donneesUtilisateur.telephoneCabinet = utilisateur.telephoneCabinet;
            donneesUtilisateur.verificationAnnuaire = utilisateur.verificationAnnuaire;
        } else if (type === 'magasin') {
            donneesUtilisateur.nomresponsable = utilisateur.nomresponsable;
            donneesUtilisateur.prenomresponsable = utilisateur.prenomresponsable;
            donneesUtilisateur.nomMagasin = utilisateur.nomMagasin;
            donneesUtilisateur.telephoneMagasin = utilisateur.telephoneMagasin;
            donneesUtilisateur.adresseMapUrl = utilisateur.adresseMapUrl;
            donneesUtilisateur.emailMagasin = utilisateur.emailMagasin;
            donneesUtilisateur.logoUrl = utilisateur.logoUrl;
            donneesUtilisateur.produitsActifs = utilisateur.produitsActifs;
        }

        res.status(200).json({ 
            succes: true, 
            token, 
            type,
            utilisateur: donneesUtilisateur
        });
        
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- METTRE À JOUR ALLERGIES ---
exports.mettreAJourAllergies = async (req, res) => {
    try {
        const { email, allergies } = req.body;
        const personne = await PersonneAllergique.findOneAndUpdate({ email }, { $set: { allergies } }, { new: true });
        if (!personne) return res.status(404).json({ succes: false, message: "Personne non trouvée" });
        res.status(200).json({ succes: true, message: "Allergies mises à jour" });
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- MOT DE PASSE OUBLIÉ ---
exports.motDePasseOublie = async (req, res) => {
    try {
        const { email } = req.body;
        
        let utilisateur = await PersonneAllergique.findOne({ email });
        let type = 'personneAllergique';
        if (!utilisateur) { utilisateur = await Medecin.findOne({ email }); type = 'medecin'; }
        if (!utilisateur) { utilisateur = await Magasin.findOne({ email }); type = 'magasin'; }
        if (!utilisateur) return res.status(404).json({ succes: false, message: "❌ Aucun compte associé à cet email" });

        const codeOTP = genererOTP();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 5);

        utilisateur.codeOTP = codeOTP;
        utilisateur.expirationOTP = expirationOTP;
        await utilisateur.save();

        const prenom = utilisateur.prenom || utilisateur.prenomresponsable;
        const emailEnvoye = await envoyerEmail(utilisateur.email, prenom, codeOTP);
        
        if (!emailEnvoye) {
            utilisateur.codeOTP = undefined;
            utilisateur.expirationOTP = undefined;
            await utilisateur.save();
            return res.status(400).json({ 
                succes: false, 
                message: "❌ Impossible d'envoyer l'email. Adresse invalide." 
            });
        }

        res.status(200).json({ 
            succes: true, 
            message: "✅ Code de réinitialisation envoyé à votre email",
            type 
        });
        
    } catch (err) { 
        console.error(err); 
        res.status(500).json({ succes: false, message: "Erreur serveur" }); 
    }
};

// --- RÉINITIALISER MOT DE PASSE ---
exports.reinitialiserMotDePasse = async (req, res) => {
    try {
        const { email, codeOTP, nouveauMotDePasse } = req.body;
        
        let utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) { utilisateur = await Medecin.findOne({ email }); }
        if (!utilisateur) { utilisateur = await Magasin.findOne({ email }); }
        if (!utilisateur) return res.status(404).json({ succes: false, message: "Utilisateur non trouvé" });

        if (!utilisateur.codeOTP || utilisateur.codeOTP !== codeOTP) 
            return res.status(400).json({ succes: false, message: "Code invalide" });
        
        if (new Date() > utilisateur.expirationOTP) 
            return res.status(400).json({ succes: false, message: "Code expiré" });

        const motDePasseHash = await bcrypt.hash(nouveauMotDePasse, 10);
        utilisateur.motDePasse = motDePasseHash;
        utilisateur.codeOTP = undefined;
        utilisateur.expirationOTP = undefined;
        await utilisateur.save();

        res.status(200).json({ succes: true, message: "Mot de passe réinitialisé avec succès" });
        
    } catch (err) { 
        console.error(err); 
        res.status(500).json({ succes: false, message: "Erreur serveur" }); 
    }
};

// --- VÉRIFIER CODE DE RÉINITIALISATION ---
exports.verifierCodeReinitialisation = async (req, res) => {
    try {
        const { email, codeOTP } = req.body;
        
        let utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) { utilisateur = await Medecin.findOne({ email }); }
        if (!utilisateur) { utilisateur = await Magasin.findOne({ email }); }
        
        if (!utilisateur) {
            return res.status(404).json({ message: "Utilisateur non trouvé" });
        }

        if (!utilisateur.codeOTP || utilisateur.codeOTP !== codeOTP) {
            return res.status(400).json({ message: "Code invalide" });
        }

        if (new Date() > utilisateur.expirationOTP) {
            return res.status(400).json({ message: "Code expiré" });
        }

        res.json({ succes: true, message: "Code valide" });
        
    } catch (error) {
        console.error("❌ Erreur vérification code:", error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};

// --- VÉRIFIER MÉDECIN PAR EMAIL (API POUR ADMIN) ---
exports.verifierMedecinParEmail = async (req, res) => {
    try {
        const { email } = req.body;
        const verification = medecinVerificationService.verifierParEmail(email);
        res.json({ succes: true, verification });
    } catch (error) {
        console.error("Erreur vérification médecin:", error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};

// --- RÉCUPÉRER PROFIL COMPLET PAR EMAIL ---
exports.getProfilComplet = async (req, res) => {
    try {
        const { email } = req.params;
        const decodedEmail = decodeURIComponent(email);

        let utilisateur = await PersonneAllergique.findOne({ email: decodedEmail });
        let type = 'personneAllergique';
        if (!utilisateur) {
            utilisateur = await Medecin.findOne({ email: decodedEmail });
            type = 'medecin';
        }
        if (!utilisateur) {
            utilisateur = await Magasin.findOne({ email: decodedEmail });
            type = 'magasin';
        }

        if (!utilisateur) {
            return res.status(404).json({ succes: false, message: 'Utilisateur non trouvé' });
        }

        const utilisateurObject = utilisateur.toObject();
        delete utilisateurObject.motDePasse;

        res.status(200).json({ succes: true, type, utilisateur: utilisateurObject });
    } catch (error) {
        console.error('Erreur récupération profil complet:', error);
        res.status(500).json({ succes: false, message: 'Erreur serveur' });
    }
};

// --- METTRE À JOUR ALLERGIES ---
exports.mettreAJourAllergies = async (req, res) => {
    try {
        const { email, allergies } = req.body;

        if (!email || !allergies || !Array.isArray(allergies)) {
            return res.status(400).json({ 
                succes: false, 
                message: "Email et tableau d'allergies requis" 
            });
        }

        const utilisateur = await PersonneAllergique.findOne({ email });
        if (!utilisateur) {
            return res.status(404).json({ 
                succes: false, 
                message: "Utilisateur non trouvé" 
            });
        }

        // Convertir en minuscules et mettre à jour
        utilisateur.allergies = allergies.map(a => a.toLowerCase());
        await utilisateur.save();

        res.status(200).json({ 
            succes: true, 
            message: "✅ Allergies mises à jour avec succès",
            allergies: utilisateur.allergies
        });

    } catch (error) {
        console.error("❌ Erreur mise à jour allergies:", error);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- RÉCUPÉRER MÉDECINS PAR SPÉCIALITÉ ---
exports.getMedecinsParSpecialite = async (req, res) => {
    try {
        const { specialite } = req.params;
        const medecins = medecinVerificationService.getMedecinsParSpecialite(specialite);
        res.json({
            succes: true,
            medecins: medecins,
            count: medecins.length
        });
    } catch (error) {
        console.error("Erreur:", error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};