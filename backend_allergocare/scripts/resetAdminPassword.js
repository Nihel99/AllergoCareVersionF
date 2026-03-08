const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
require('dotenv').config({ path: '../.env' });

const resetAdminPassword = async () => {
    try {
        await mongoose.connect(process.env.DATABASE);
        console.log('✅ Connecté à MongoDB');

        const nouveauMotDePasse = 'admin123';
        
        const salt = await bcrypt.genSalt(10);
        const hash = await bcrypt.hash(nouveauMotDePasse, salt);

        const result = await mongoose.connection.db.collection('admins').updateOne(
            { email: 'admin@test.com' },
            { $set: { motDePasse: hash } }
        );

        if (result.modifiedCount > 0) {
            console.log('\n✅ MOT DE PASSE RÉINITIALISÉ AVEC SUCCÈS !\n');
            console.log('📧 Email: admin@test.com');
            console.log('🔑 Nouveau mot de passe:', nouveauMotDePasse);
        } else {
            console.log('❌ Admin non trouvé avec cet email');
            
            const nouvelAdmin = {
                nom: 'Administrateur',
                email: 'admin@test.com',
                motDePasse: hash,
                role: 'admin',
                createdAt: new Date()
            };
            
            await mongoose.connection.db.collection('admins').insertOne(nouvelAdmin);
            console.log('✅ Nouvel admin créé avec succès !');
            console.log('📧 Email: admin@test.com');
            console.log('🔑 Mot de passe:', nouveauMotDePasse);
        }

        process.exit();
    } catch (error) {
        console.error('❌ Erreur:', error);
        process.exit(1);
    }
};

resetAdminPassword();