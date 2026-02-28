// Contrôleur admin basique pour tester
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Admin = require('../models/Admin');

// Connexion admin
exports.connexionAdmin = async (req, res) => {
    try {
        const { email, motDePasse } = req.body;
        
        // Pour tester, on accepte un admin par défaut
        if (email === 'admin@allergocare.com' && motDePasse === 'Admin123!') {
            
            // Vérifier si l'admin existe dans la base de données
            let admin = await Admin.findOne({ email });
            
            // S'il n'existe pas, le créer
            if (!admin) {
                const motDePasseHash = await bcrypt.hash(motDePasse, 10);
                admin = new Admin({
                    nom: 'Administrateur',
                    email: email,
                    motDePasse: motDePasseHash
                });
                await admin.save();
            }
            
            const token = jwt.sign(
                { id: admin._id, role: 'admin' }, 
                process.env.JWT_SECRET || 'VOTRE_CLE_SECRETE', 
                { expiresIn: '24h' }
            );

            res.status(200).json({ 
                succes: true, 
                token,
                admin: {
                    id: admin._id,
                    nom: admin.nom,
                    email: admin.email,
                    role: 'admin'
                }
            });
        } else {
            res.status(401).json({ 
                succes: false, 
                message: "Email ou mot de passe incorrect" 
            });
        }
        
    } catch (err) {
        console.error("Erreur connexion admin:", err);
        res.status(500).json({ 
            succes: false, 
            message: "Erreur serveur" 
        });
    }
};