const mongoose = require('mongoose');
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

const listerAdmins = async () => {
    try {
        const connected = await connectDB();
        if (!connected) process.exit(1);

        const admins = await mongoose.connection.db.collection('admins').find({}).toArray();

        console.log('\n' + '='.repeat(70));
        console.log('📋 LISTE DE TOUS LES ADMINISTRATEURS');
        console.log('='.repeat(70));
        
        if (admins.length === 0) {
            console.log('   Aucun administrateur trouvé');
        } else {
            admins.forEach((admin, index) => {
                console.log(`\n👤 ADMIN ${index + 1}:`);
                console.log(`   ID        : ${admin._id}`);
                console.log(`   Nom       : ${admin.nom}`);
                console.log(`   Email     : ${admin.email}`);
                console.log(`   Rôle      : ${admin.role}`);
                console.log(`   Date      : ${admin.dateCreation?.toLocaleString() || 'Non définie'}`);
                console.log(`   Dernière connexion : ${admin.derniereConnexion?.toLocaleString() || 'Jamais'}`);
            });
        }

        console.log('\n' + '='.repeat(70));
        console.log(`📊 TOTAL: ${admins.length} administrateur(s)`);
        console.log('='.repeat(70));

        process.exit(0);

    } catch (error) {
        console.error('❌ Erreur:', error);
        process.exit(1);
    }
};

listerAdmins();