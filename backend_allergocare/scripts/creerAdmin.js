const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const connectDB = async () => {
    try {
        await mongoose.connect(process.env.DATABASE);
        console.log(' Connecté à MongoDB');
        return true;
    } catch (error) {
        console.error(' Erreur de connexion MongoDB:', error.message);
        return false;
    }
};

const ajouterNouvelAdmin = async () => {
    try {
        const connected = await connectDB();
        if (!connected) process.exit(1);

        // ✏️ MODIFIEZ CES INFORMATIONS POUR CHAQUE NOUVEL ADMIN
        const nouvelAdmin = {
            nom: 'isra',                    // Nom du nouvel admin
            email: 'saroura@gmail.com',       // Email du nouvel admin (doit être unique)
            motDePasse: 'saroura123',         // Mot de passe du nouvel admin
            role: 'admin'                     // Ne pas changer
        };
                const nouvelAdmin1 = {
            nom: 'nihel',                    // Nom du nouvel admin
            email: 'nihelbenhamida41@gmail.com',       // Email du nouvel admin (doit être unique)
            motDePasse: 'nihel@99#nihel#1',         // Mot de passe du nouvel admin
            role: 'admin'                     // Ne pas changer
        };


        console.log('\n🔍 Vérification si l\'email existe déjà...');
        
        // Vérifier si un admin avec cet email existe déjà
        const adminExistant = await mongoose.connection.db.collection('admins').findOne({ 
            email: nouvelAdmin.email 
        });

        if (adminExistant) {
            console.log('\n IMPOSSIBLE D\'AJOUTER : Cet email est déjà utilisé !\n');
            console.log(' Email:', adminExistant.email);
            console.log(' Nom:', adminExistant.nom);
            console.log(' ID:', adminExistant._id);
            console.log('\n Choisissez un autre email pour le nouvel admin');
            process.exit(1);
        }

        // Hacher le mot de passe
        const salt = await bcrypt.genSalt(10);
        const motDePasseHash = await bcrypt.hash(nouvelAdmin.motDePasse, salt);

        // Créer le nouvel admin
        const adminACreer = {
            nom: nouvelAdmin.nom,
            email: nouvelAdmin.email,
            motDePasse: motDePasseHash,
            role: 'admin',
            dateCreation: new Date(),
            derniereConnexion: null,
            codeOTP: null,
            expirationOTP: null
        };

        // Sauvegarder dans la base de données
        const result = await mongoose.connection.db.collection('admins').insertOne(adminACreer);

        console.log('\n NOUVEL ADMIN AJOUTÉ AVEC SUCCÈS !\n');
        console.log('  Email de connexion:', nouvelAdmin.email);
        console.log('  Mot de passe:', nouvelAdmin.motDePasse);
        console.log('  Nom:', nouvelAdmin.nom);
        console.log('  ID:', result.insertedId);
        console.log('\n Donnez ces informations au nouvel admin pour qu\'il puisse se connecter :');
        console.log('   Email: ', nouvelAdmin.email);
        console.log('   Mot de passe: ', nouvelAdmin.motDePasse);
        console.log('   (Il pourra changer son mot de passe plus tard)');

        // Afficher tous les admins existants
        const tousLesAdmins = await mongoose.connection.db.collection('admins').find({}).toArray();
        console.log('\n LISTE DE TOUS LES ADMINS :');
        tousLesAdmins.forEach((admin, index) => {
            console.log(` ${index + 1}. ${admin.nom} - ${admin.email}`);
        });
        process.exit(0);

    } catch (error) {
        console.error(' Erreur:', error);
        process.exit(1);
    }
};

// Exécuter la fonction
ajouterNouvelAdmin();