const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const path = require('path');
const readline = require('readline');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
});

const poserQuestion = (query) => {
    return new Promise((resolve) => {
        rl.question(query, (answer) => {
            resolve(answer);
        });
    });
};

const poserMotDePasse = (query) => {
    return new Promise((resolve) => {
        const stdin = process.stdin;
        const stdout = process.stdout;
        
        stdout.write(query);
        
        stdin.setRawMode(true);
        stdin.resume();
        stdin.setEncoding('utf8');
        
        let password = '';
        
        const onData = (char) => {
            const code = char.charCodeAt(0);
            
            if (code === 13 || code === 10) {
                stdin.removeListener('data', onData);
                stdin.setRawMode(false);
                stdin.pause();
                stdout.write('\n');
                resolve(password);
                return;
            }
            
            if (code === 127 || code === 8) {
                if (password.length > 0) {
                    password = password.slice(0, -1);
                    stdout.write('\b \b');
                }
                return;
            }
            
            password += char;
            stdout.write('*');
        };
        
        stdin.on('data', onData);
    });
};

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

const reinitialiserMotDePasse = async () => {
    try {
        console.log('\n' + '='.repeat(60));
        console.log('🔑 RÉINITIALISATION DE MOT DE PASSE ADMIN');
        console.log('='.repeat(60) + '\n');

        const connected = await connectDB();
        if (!connected) {
            rl.close();
            process.exit(1);
        }

        // Afficher la liste des admins
        const admins = await mongoose.connection.db.collection('admins').find({}).toArray();
        
        if (admins.length === 0) {
            console.log('❌ Aucun administrateur trouvé !');
            rl.close();
            process.exit(1);
        }

        console.log('📋 Admins disponibles :');
        admins.forEach((admin, index) => {
            console.log(`   ${index + 1}. ${admin.nom} - ${admin.email}`);
        });
        console.log('');

        const email = await poserQuestion('📧 Email de l\'admin à modifier : ');

        const admin = await mongoose.connection.db.collection('admins').findOne({ email });

        if (!admin) {
            console.log(`❌ Aucun admin avec l'email ${email} trouvé !`);
            rl.close();
            process.exit(1);
        }

        console.log(`\n✅ Admin trouvé : ${admin.nom}`);
        console.log('🔑 Nouveau mot de passe (6 caractères minimum):');
        
        const nouveauMotDePasse = await poserMotDePasse('   Nouveau mot de passe : ');
        const confirmation = await poserMotDePasse('   Confirmez le mot de passe : ');

        if (nouveauMotDePasse !== confirmation) {
            console.log('\n❌ Les mots de passe ne correspondent pas !');
            rl.close();
            process.exit(1);
        }

        if (nouveauMotDePasse.length < 6) {
            console.log('\n❌ Le mot de passe doit contenir au moins 6 caractères !');
            rl.close();
            process.exit(1);
        }

        const salt = await bcrypt.genSalt(10);
        const hash = await bcrypt.hash(nouveauMotDePasse, salt);

        await mongoose.connection.db.collection('admins').updateOne(
            { email: email },
            { $set: { motDePasse: hash } }
        );

        console.log('\n' + '='.repeat(60));
        console.log('✅ MOT DE PASSE RÉINITIALISÉ AVEC SUCCÈS !');
        console.log('='.repeat(60));
        console.log(`📧 Email    : ${email}`);
        console.log(`👤 Nom      : ${admin.nom}`);
        console.log(`🔑 Nouveau mot de passe : ${nouveauMotDePasse}`);
        console.log('='.repeat(60));

        rl.close();
        process.exit(0);

    } catch (error) {
        console.error('\n❌ Erreur:', error);
        rl.close();
        process.exit(1);
    }
};

reinitialiserMotDePasse();