const mongoose = require('mongoose');
require('dotenv').config({ path: '../.env' });

async function ajouterOTP() {
    try {
        await mongoose.connect(process.env.DATABASE);
        console.log('✅ Connecté à MongoDB');

        const result = await mongoose.connection.db.collection('admins').updateMany(
            {},
            { $set: { codeOTP: null, expirationOTP: null } }
        );

        console.log(`✅ ${result.modifiedCount} admins mis à jour`);
        
        const admins = await mongoose.connection.db.collection('admins').find({}).toArray();
        console.log('\n📋 Admins:');
        admins.forEach(a => console.log(`- ${a.email}`));

        process.exit();
    } catch (error) {
        console.error('❌ Erreur:', error);
        process.exit(1);
    }
}

ajouterOTP();