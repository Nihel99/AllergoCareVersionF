const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const connectDB = async () => {
    try {
        await mongoose.connect(process.env.DATABASE);
        console.log('✅ Connecté à MongoDB');
        return true;
    } catch (error) {
        console.error('❌ Erreur de connexion MongoDB:', error.message);
        return false;
    }
};

const verifierAdmin = async () => {
    try {
        const connected = await connectDB();
        if (!connected) process.exit(1);

        const email = 'saroura@gmail.com';
        const motDePasse = 'saroura123';

        console.log('\n🔍 RECHERCHE DE L\'ADMIN...\n');
        
        // Chercher l'admin
        const admin = await mongoose.connection.db.collection('admins').findOne({ 
            email: email 
        });

        if (!admin) {
            console.log('❌ ADMIN NON TROUVÉ !');
            console.log('📧 Email recherché:', email);
            process.exit(1);
        }

        console.log('✅ ADMIN TROUVÉ !\n');
        console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        console.log('📧 Email:', admin.email);
        console.log('👤 Nom:', admin.nom);
        console.log('🆔 ID:', admin._id);
        console.log('🔑 Mot de passe (hashé):', admin.motDePasse);
        console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

        // Tester le mot de passe
        const motDePasseValide = await bcrypt.compare(motDePasse, admin.motDePasse);
        
        if (motDePasseValide) {
            console.log('✅ MOT DE PASSE CORRECT !');
            console.log('   Vous pouvez vous connecter avec:');
            console.log('   📧 Email:', email);
            console.log('   🔑 Mot de passe:', motDePasse);
        } else {
            console.log('❌ MOT DE PASSE INCORRECT !');
            console.log('   Le mot de passe stocké ne correspond pas à:', motDePasse);
            
            // Créer un nouveau hash pour vérifier
            const salt = await bcrypt.genSalt(10);
            const nouveauHash = await bcrypt.hash(motDePasse, salt);
            console.log('\n📝 Nouveau hash qui serait créé:', nouveauHash);
        }

        process.exit(0);

    } catch (error) {
        console.error('❌ Erreur:', error);
        process.exit(1);
    }
};

verifierAdmin();