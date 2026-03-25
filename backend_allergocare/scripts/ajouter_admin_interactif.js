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

const ajouterAdmin = async () => {
    try {
        console.log('\n' + '='.repeat(60));
        console.log('📝 AJOUT D\'UN NOUVEL ADMINISTRATEUR');
        console.log('='.repeat(60) + '\n');

        const connected = await connectDB();
        if (!connected) {
            rl.close();
            process.exit(1);
        }

        const nom = await poserQuestion('👤 Nom complet de l\'admin : ');
        
        let email;
        let adminExistant;
        
        do {
            email = await poserQuestion('📧 Email (doit être unique) : ');
            
            if (!email.includes('@') || !email.includes('.')) {
                console.log('❌ Email invalide. Veuillez entrer un email valide.');
                continue;
            }
            
            adminExistant = await mongoose.connection.db.collection('admins').findOne({ email });
            
            if (adminExistant) {
                console.log(`❌ Un admin avec l'email ${email} existe déjà !`);
                console.log(`   Nom: ${adminExistant.nom}`);
            }
        } while (adminExistant || !email.includes('@') || !email.includes('.'));

        console.log('🔑 Mot de passe (6 caractères minimum):');
        const motDePasse = await poserMotDePasse('   Mot de passe : ');
        
        const motDePasseConfirmation = await poserMotDePasse('   Confirmez le mot de passe : ');
        
        if (motDePasse !== motDePasseConfirmation) {
            console.log('\n❌ Les mots de passe ne correspondent pas !');
            rl.close();
            process.exit(1);
        }

        if (motDePasse.length < 6) {
            console.log('\n❌ Le mot de passe doit contenir au moins 6 caractères !');
            rl.close();
            process.exit(1);
        }

        console.log('\n⏳ Création de l\'admin en cours...');

        const salt = await bcrypt.genSalt(10);
        const motDePasseHash = await bcrypt.hash(motDePasse, salt);

        const nouvelAdmin = {
            nom: nom,
            email: email,
            motDePasse: motDePasseHash,
            role: 'admin',
            dateCreation: new Date(),
            derniereConnexion: null,
            codeOTP: null,
            expirationOTP: null
        };

        const result = await mongoose.connection.db.collection('admins').insertOne(nouvelAdmin);

        console.log('\n' + '='.repeat(60));
        console.log('✅ ADMIN AJOUTÉ AVEC SUCCÈS !');
        console.log('='.repeat(60));
        console.log(`📧 Email    : ${email}`);
        console.log(`👤 Nom      : ${nom}`);
        console.log(`🆔 ID       : ${result.insertedId}`);
        console.log('='.repeat(60));

        const tousLesAdmins = await mongoose.connection.db.collection('admins').find({}).toArray();
        console.log('\n📋 LISTE DE TOUS LES ADMINS :');
        tousLesAdmins.forEach((admin, index) => {
            console.log(`   ${index + 1}. ${admin.nom} - ${admin.email}`);
        });

        rl.close();
        process.exit(0);

    } catch (error) {
        console.error('\n❌ Erreur:', error);
        rl.close();
        process.exit(1);
    }
};

ajouterAdmin(); // ← C'EST TOUT, RIEN D'AUTRE APRÈSnode ajouter_admin_interactif.js