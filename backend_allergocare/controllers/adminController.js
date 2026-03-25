const PersonneAllergique = require('../models/PersonneAllergique');
const Medecin = require('../models/Medecin');
const Magasin = require('../models/Magasin');
const Admin = require('../models/Admin');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS
    }
});

// --- FONCTION D'ENVOI D'EMAIL D'ACCEPTATION POUR MÉDECIN ---
const envoyerEmailAcceptationMedecin = async (email, nom, prenom) => {
    const html = `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.1);">
            <div style="background: linear-gradient(135deg, #4CAF86 0%, #50A5D5 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: white; margin: 0; font-size: 28px;">AllergoCare</h1>
                <p style="color: rgba(255,255,255,0.9); margin: 10px 0 0;">Votre partenaire de confiance</p>
            </div>
            
            <div style="background-color: #ffffff; padding: 30px;">
                <h2 style="color: #333; margin-top: 0;">Bonjour ${prenom} ${nom},</h2>
                
                <p style="font-size: 16px; color: #555; line-height: 1.6;">
                    Nous avons le plaisir de vous informer que votre compte a été 
                    <strong style="color: #4CAF86;">validé avec succès</strong> par notre équipe administrative.
                </p>
                
                <div style="background-color: #f0f9f0; border-left: 4px solid #4CAF86; padding: 20px; margin: 25px 0; border-radius: 5px;">
                    <p style="margin: 0; color: #2e7d32; font-weight: bold; font-size: 18px;">✅ COMPTE VALIDÉ</p>
                    <p style="margin: 10px 0 0; color: #555;">
                        Votre dossier a été examiné et toutes les informations fournies sont conformes.
                        Vous pouvez dès à présent vous connecter et accéder à votre espace dédié.
                    </p>
                </div>
                
                <div style="text-align: center; margin: 30px 0;">
                    <a href="http://localhost:8000/connexion" 
                       style="background: linear-gradient(135deg, #4CAF86 0%, #50A5D5 100%); 
                              color: white; 
                              padding: 14px 30px; 
                              text-decoration: none; 
                              border-radius: 50px; 
                              font-weight: bold;
                              display: inline-block;">
                        ACCÉDER À MON ESPACE
                    </a>
                </div>
                
                <p style="color: #777; font-size: 14px; margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
                    Nous vous souhaitons une excellente expérience sur AllergoCare.<br>
                    L'équipe AllergoCare reste à votre disposition pour toute question.
                </p>
            </div>
            
            <div style="background-color: #f5f5f5; padding: 20px; text-align: center;">
                <p style="margin: 0; color: #888; font-size: 12px;">
                    © 2024 AllergoCare - Tous droits réservés<br>
                    Cet email est un message automatique, merci de ne pas y répondre.
                </p>
            </div>
        </div>
    `;

    await transporter.sendMail({
        from: 'AllergoCare <isramachlouch2004@gmail.com>',
        to: email,
        subject: '✅ Votre compte AllergoCare a été validé',
        html: html
    });
};

// --- FONCTION D'ENVOI D'EMAIL DE REFUS POUR MÉDECIN ---
const envoyerEmailRefusMedecin = async (email, nom, prenom, raisonRefus) => {
    const html = `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.1);">
            <div style="background: linear-gradient(135deg, #FBD85C 0%, #F9A826 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: white; margin: 0; font-size: 28px;">AllergoCare</h1>
                <p style="color: rgba(255,255,255,0.9); margin: 10px 0 0;">Votre partenaire de confiance</p>
            </div>
            
            <div style="background-color: #ffffff; padding: 30px;">
                <h2 style="color: #333; margin-top: 0;">Bonjour ${prenom} ${nom},</h2>
                
                <p style="font-size: 16px; color: #555; line-height: 1.6;">
                    Nous avons examiné votre demande d'inscription sur AllergoCare.
                </p>
                
                <div style="background-color: #fff3e0; border-left: 4px solid #F9A826; padding: 20px; margin: 25px 0; border-radius: 5px;">
                    <p style="margin: 0; color: #e65100; font-weight: bold; font-size: 18px;">📋 COMPTE NON VALIDÉ</p>
                    <p style="margin: 15px 0 0; color: #555;">
                        ${raisonRefus}
                    </p>
                </div>
                
                <p style="color: #555; margin: 20px 0;">
                    Vous pouvez soumettre une nouvelle demande en vous assurant que toutes les informations fournies sont correctes et complètes.
                </p>
                
                <div style="background-color: #f5f5f5; padding: 20px; border-radius: 8px; margin: 25px 0;">
                    <p style="margin: 0; color: #333; font-weight: bold;">Pour toute assistance :</p>
                    <p style="margin: 10px 0 0; color: #666;">
                        📧 support@allergocare.com<br>
                        📞 +216 XX XXX XXX
                    </p>
                </div>
                
        
            </div>
            
            <div style="background-color: #f5f5f5; padding: 20px; text-align: center;">
                <p style="margin: 0; color: #888; font-size: 12px;">
                    © 2024 AllergoCare - Tous droits réservés<br>
                    Cet email est un message automatique.
                </p>
            </div>
        </div>
    `;

    await transporter.sendMail({
        from: 'AllergoCare <isramachlouch2004@gmail.com>',
        to: email,
        subject: '📋 Information concernant votre inscription',
        html: html
    });
};

// --- FONCTION D'ENVOI D'EMAIL D'ACCEPTATION POUR MAGASIN ---
const envoyerEmailAcceptationMagasin = async (email, nomresponsable, prenomresponsable, nomMagasin) => {
    const html = `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.1);">
            <div style="background: linear-gradient(135deg, #4CAF86 0%, #50A5D5 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: white; margin: 0; font-size: 28px;">AllergoCare</h1>
                <p style="color: rgba(255,255,255,0.9); margin: 10px 0 0;">Votre partenaire de confiance</p>
            </div>
            
            <div style="background-color: #ffffff; padding: 30px;">
                <h2 style="color: #333; margin-top: 0;">Bonjour ${prenomresponsable} ${nomresponsable},</h2>
                
                <p style="font-size: 16px; color: #555; line-height: 1.6;">
                    Nous avons le plaisir de vous informer que votre compte magasin 
                    <strong style="color: #4CAF86;">"${nomMagasin}"</strong> a été validé avec succès.
                </p>
                
                <div style="background-color: #f0f9f0; border-left: 4px solid #4CAF86; padding: 20px; margin: 25px 0; border-radius: 5px;">
                    <p style="margin: 0; color: #2e7d32; font-weight: bold; font-size: 18px;">✅ COMPTE MAGASIN VALIDÉ</p>
                    <p style="margin: 10px 0 0; color: #555;">
                        Votre dossier a été examiné et toutes les informations fournies sont conformes.
                        Vous pouvez dès à présent vous connecter et accéder à votre espace dédié.
                    </p>
                </div>
                
                <div style="text-align: center; margin: 30px 0;">
                    <a href="http://localhost:8000/connexion" 
                       style="background: linear-gradient(135deg, #4CAF86 0%, #50A5D5 100%); 
                              color: white; 
                              padding: 14px 30px; 
                              text-decoration: none; 
                              border-radius: 50px; 
                              font-weight: bold;
                              display: inline-block;">
                        ACCÉDER À MON ESPACE MAGASIN
                    </a>
                </div>
            </div>
            
            <div style="background-color: #f5f5f5; padding: 20px; text-align: center;">
                <p style="margin: 0; color: #888; font-size: 12px;">
                    © 2024 AllergoCare - Tous droits réservés
                </p>
            </div>
        </div>
    `;

    await transporter.sendMail({
        from: 'AllergoCare <isramachlouch2004@gmail.com>',
        to: email,
        subject: '✅ Votre compte magasin AllergoCare a été validé',
        html: html
    });
};

// --- FONCTION D'ENVOI D'EMAIL DE REFUS POUR MAGASIN ---
const envoyerEmailRefusMagasin = async (email, nomresponsable, prenomresponsable, nomMagasin, raisonRefus) => {
    const html = `
        <div style="font-family: 'Segoe UI', Arial, sans-serif; max-width: 600px; margin: 0 auto; border-radius: 10px; overflow: hidden; box-shadow: 0 4px 10px rgba(0,0,0,0.1);">
            <div style="background: linear-gradient(135deg, #FBD85C 0%, #F9A826 100%); padding: 30px 20px; text-align: center;">
                <h1 style="color: white; margin: 0; font-size: 28px;">AllergoCare</h1>
                <p style="color: rgba(255,255,255,0.9); margin: 10px 0 0;">Votre partenaire de confiance</p>
            </div>
            
            <div style="background-color: #ffffff; padding: 30px;">
                <h2 style="color: #333; margin-top: 0;">Bonjour ${prenomresponsable} ${nomresponsable},</h2>
                
                <p style="font-size: 16px; color: #555; line-height: 1.6;">
                    Nous avons examiné votre demande d'inscription pour le magasin "${nomMagasin}".
                </p>
                
                <div style="background-color: #fff3e0; border-left: 4px solid #F9A826; padding: 20px; margin: 25px 0; border-radius: 5px;">
                    <p style="margin: 0; color: #e65100; font-weight: bold; font-size: 18px;">📋 COMPTE NON VALIDÉ</p>
                    <p style="margin: 15px 0 0; color: #555;">
                        ${raisonRefus}
                    </p>
                </div>
                
                <p style="color: #555; margin: 20px 0;">
                    Vous pouvez soumettre une nouvelle demande en vous assurant que toutes les informations fournies sont correctes.
                </p>
                
                <div style="text-align: center; margin: 30px 0;">
                    <a href="http://localhost:8000/inscription" 
                       style="background: #50A5D5; 
                              color: white; 
                              padding: 14px 30px; 
                              text-decoration: none; 
                              border-radius: 50px; 
                              font-weight: bold;
                              display: inline-block;">
                        NOUVELLE INSCRIPTION
                    </a>
                </div>
            </div>
            
            <div style="background-color: #f5f5f5; padding: 20px; text-align: center;">
                <p style="margin: 0; color: #888; font-size: 12px;">
                    © 2024 AllergoCare - Tous droits réservés
                </p>
            </div>
        </div>
    `;

    await transporter.sendMail({
        from: 'AllergoCare <isramachlouch2004@gmail.com>',
        to: email,
        subject: '📋 Information concernant votre inscription magasin',
        html: html
    });
};

// --- CONNEXION ADMIN ---
exports.connexionAdmin = async (req, res) => {
    try {
        const { email, motDePasse } = req.body;
        
        const admin = await Admin.findOne({ email });
        
        if (!admin) {
            return res.status(401).json({ 
                succes: false, 
                message: "Email ou mot de passe incorrect" 
            });
        }

        const valide = await bcrypt.compare(motDePasse, admin.motDePasse);
        if (!valide) {
            return res.status(401).json({ 
                succes: false, 
                message: "Email ou mot de passe incorrect" 
            });
        }

        admin.derniereConnexion = new Date();
        await admin.save();

        const token = jwt.sign(
            { id: admin._id, role: 'admin' }, 
            process.env.JWT_SECRET || 'CLE_SECRETE', 
            { expiresIn: '24h' }
        );

        res.json({ 
            succes: true, 
            token,
            admin: {
                id: admin._id,
                nom: admin.nom,
                email: admin.email
            }
        });
        
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: "Erreur serveur" });
    }
};

// --- MOT DE PASSE OUBLIÉ ADMIN ---
exports.motDePasseOublieAdmin = async (req, res) => {
    try {
        const { email } = req.body;
        
        const admin = await Admin.findOne({ email });
        if (!admin) {
            return res.status(404).json({ 
                succes: false, 
                message: "Aucun compte avec cet email" 
            });
        }

        const codeOTP = Math.floor(100000 + Math.random() * 900000).toString();
        const expirationOTP = new Date();
        expirationOTP.setMinutes(expirationOTP.getMinutes() + 10);

        await transporter.sendMail({
            from: 'AllergoCare <isramachlouch2004@gmail.com>',
            to: email,
            subject: '🔐 Code de réinitialisation - Admin AllergoCare',
            html: `
                <div style="font-family: Arial, sans-serif;">
                    <h2>Bonjour ${admin.nom},</h2>
                    <p>Voici votre code de réinitialisation :</p>
                    <h1 style="font-size: 48px; color: #4CAF86;">${codeOTP}</h1>
                    <p>Ce code expire dans 10 minutes.</p>
                </div>
            `
        });

        admin.codeOTP = codeOTP;
        admin.expirationOTP = expirationOTP;
        await admin.save();

        res.json({ 
            succes: true, 
            message: "Code envoyé à votre email" 
        });
        
    } catch (error) {
        console.error(error);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};

// --- VÉRIFIER CODE ADMIN ---
exports.verifierCodeAdmin = async (req, res) => {
    try {
        const { email, codeOTP } = req.body;
        
        const admin = await Admin.findOne({ email });
        if (!admin) {
            return res.status(404).json({ message: "Admin non trouvé" });
        }

        if (!admin.codeOTP || admin.codeOTP !== codeOTP) {
            return res.status(400).json({ message: "Code invalide" });
        }

        if (new Date() > admin.expirationOTP) {
            return res.status(400).json({ message: "Code expiré" });
        }

        res.json({ succes: true, message: "Code valide" });
        
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};

// --- RÉINITIALISER MOT DE PASSE ADMIN ---
exports.reinitialiserMotDePasseAdmin = async (req, res) => {
    try {
        const { email, codeOTP, nouveauMotDePasse } = req.body;
        
        const admin = await Admin.findOne({ email });
        if (!admin) {
            return res.status(404).json({ message: "Admin non trouvé" });
        }

        if (!admin.codeOTP || admin.codeOTP !== codeOTP) {
            return res.status(400).json({ message: "Code invalide" });
        }

        if (new Date() > admin.expirationOTP) {
            return res.status(400).json({ message: "Code expiré" });
        }

        const salt = await bcrypt.genSalt(10);
        const hash = await bcrypt.hash(nouveauMotDePasse, salt);

        admin.motDePasse = hash;
        admin.codeOTP = undefined;
        admin.expirationOTP = undefined;
        await admin.save();

        res.json({ succes: true, message: "Mot de passe réinitialisé" });
        
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};

// --- RÉCUPÉRER TOUS LES UTILISATEURS ---
exports.getUtilisateurs = async (req, res) => {
    try {
        const magasins = await Magasin.find().select('-motDePasse -codeOTP');
        const medecins = await Medecin.find().select('-motDePasse -codeOTP');
        const personnes = await PersonneAllergique.find().select('-motDePasse -codeOTP');
        
        const medecinsAvecVerif = medecins.map(medecin => {
            const medecinObj = medecin.toObject();
            const verification = medecinObj.verificationAnnuaire || {
                existeDansAnnuaire: false,
                niveau: "aucun",
                messageVerification: "Aucune vérification effectuée",
                detailsAnnuaire: null,
                emailCorrespond: false,
                suggestion: null
            };
            
            return {
                ...medecinObj,
                verificationAnnuaire: verification,
                existeDansAnnuaire: verification.existeDansAnnuaire,
                niveauVerification: verification.niveau,
                messageVerification: verification.messageVerification
            };
        });
        
        res.json({
            succes: true,
            magasins,
            medecins: medecinsAvecVerif,
            personnes,
            total: magasins.length + medecins.length + personnes.length
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ succes: false, message: err.message });
    }
};

// --- ACCEPTER UN UTILISATEUR (AVEC EMAIL) ---
exports.accepterUtilisateur = async (req, res) => {
    const { id, type } = req.body;
    
    try {
        let Model, userType, email, nom, prenom, nomMagasin;
        
        if (type === 'magasin') {
            Model = Magasin;
            userType = 'magasin';
        } else if (type === 'medecin') {
            Model = Medecin;
            userType = 'médecin';
        } else {
            return res.status(400).json({ 
                succes: false, 
                message: "Seuls les médecins et magasins nécessitent une validation" 
            });
        }
        
        const utilisateur = await Model.findById(id);
        if (!utilisateur) {
            return res.status(404).json({ message: "Utilisateur non trouvé" });
        }

        email = utilisateur.email;
        
        if (type === 'magasin') {
            nom = utilisateur.nomresponsable;
            prenom = utilisateur.prenomresponsable;
            nomMagasin = utilisateur.nomMagasin;
        } else {
            nom = utilisateur.nom;
            prenom = utilisateur.prenom;
        }

        await Model.findByIdAndUpdate(id, { 
            estAccepte: true, 
            statut: 'accepte',
            dateAcceptation: new Date(),
            messageRejet: null
        });

        // ✅ ENVOI DE L'EMAIL D'ACCEPTATION
        try {
            if (type === 'medecin') {
                await envoyerEmailAcceptationMedecin(email, nom, prenom);
                console.log(`📧 Email d'acceptation envoyé au médecin ${prenom} ${nom} (${email})`);
            } else if (type === 'magasin') {
                await envoyerEmailAcceptationMagasin(email, nom, prenom, nomMagasin);
                console.log(`📧 Email d'acceptation envoyé au magasin ${nomMagasin} (${email})`);
            }
        } catch (emailError) {
            console.error("❌ Erreur envoi email d'acceptation:", emailError);
        }

        res.json({ 
            succes: true, 
            message: `Compte ${userType} validé avec succès. Un email de confirmation a été envoyé.` 
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
};

// --- REJETER UN UTILISATEUR (AVEC EMAIL) ---
exports.rejeterUtilisateur = async (req, res) => {
    const { id, type, messageRejet } = req.body;
    
    try {
        let Model, userType, email, nom, prenom, nomMagasin;
        
        if (type === 'magasin') {
            Model = Magasin;
            userType = 'magasin';
        } else if (type === 'medecin') {
            Model = Medecin;
            userType = 'médecin';
        } else {
            return res.status(400).json({ 
                succes: false, 
                message: "Seuls les médecins et magasins peuvent être rejetés" 
            });
        }
        
        const utilisateur = await Model.findById(id);
        if (!utilisateur) {
            return res.status(404).json({ message: "Utilisateur non trouvé" });
        }

        email = utilisateur.email;
        
        if (type === 'magasin') {
            nom = utilisateur.nomresponsable;
            prenom = utilisateur.prenomresponsable;
            nomMagasin = utilisateur.nomMagasin;
        } else {
            nom = utilisateur.nom;
            prenom = utilisateur.prenom;
        }

        const raisonRejet = messageRejet || "Les informations fournies n'ont pas pu être vérifiées. Veuillez contacter notre support pour plus de détails.";

        await Model.findByIdAndUpdate(id, { 
            estAccepte: false, 
            statut: 'refuse',
            messageRejet: raisonRejet
        });

        // ✅ ENVOI DE L'EMAIL DE REFUS
        try {
            if (type === 'medecin') {
                await envoyerEmailRefusMedecin(email, nom, prenom, raisonRejet);
                console.log(`📧 Email de refus envoyé au médecin ${prenom} ${nom} (${email})`);
            } else if (type === 'magasin') {
                await envoyerEmailRefusMagasin(email, nom, prenom, nomMagasin, raisonRejet);
                console.log(`📧 Email de refus envoyé au magasin ${nomMagasin} (${email})`);
            }
        } catch (emailError) {
            console.error("❌ Erreur envoi email de refus:", emailError);
        }

        res.json({ 
            succes: true, 
            message: `Compte ${userType} rejeté. Un email explicatif a été envoyé.` 
        });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
};

// --- RÉCUPÉRER PROFIL ADMIN ---
exports.getProfilAdmin = async (req, res) => {
    try {
        const admin = await Admin.findById(req.user.id).select('-motDePasse');
        res.json({ succes: true, admin });
    } catch (err) {
        console.error(err);
        res.status(500).json({ message: err.message });
    }
};

// --- METTRE À JOUR PROFIL ADMIN ---
exports.updateProfilAdmin = async (req, res) => {
    try {
        const { nom, email, motDePasseActuel, nouveauMotDePasse } = req.body;
        
        const admin = await Admin.findById(req.user.id);
        if (!admin) return res.status(404).json({ message: "Admin non trouvé" });

        if (email && email !== admin.email) {
            const existe = await Admin.findOne({ email });
            if (existe) return res.status(400).json({ message: "Email déjà utilisé" });
        }

        if (nom) admin.nom = nom;
        if (email) admin.email = email;

        if (nouveauMotDePasse) {
            if (!motDePasseActuel) {
                return res.status(400).json({ message: "Mot de passe actuel requis" });
            }
            const valide = await bcrypt.compare(motDePasseActuel, admin.motDePasse);
            if (!valide) {
                return res.status(400).json({ message: "Mot de passe actuel incorrect" });
            }
            const salt = await bcrypt.genSalt(10);
            admin.motDePasse = await bcrypt.hash(nouveauMotDePasse, salt);
        }

        await admin.save();

        res.json({ 
            succes: true, 
            message: "Profil mis à jour",
            admin: {
                id: admin._id,
                nom: admin.nom,
                email: admin.email
            }
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: "Erreur serveur" });
    }
};