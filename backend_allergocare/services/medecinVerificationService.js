const fs = require('fs');
const path = require('path');

class MedecinVerificationService {
    constructor() {
        this.annuaireMedecins = [];
        this.loadAnnuaire();
    }

    loadAnnuaire() {
        try {
            const filePath = path.join(__dirname, '../data/annuaire-des-medecins-prives-portail-od (1).json');
            if (fs.existsSync(filePath)) {
                const data = fs.readFileSync(filePath, 'utf8');
                this.annuaireMedecins = JSON.parse(data);
                console.log(`✅ Annuaire des médecins chargé: ${this.annuaireMedecins.length} médecins`);
                
                const specialites = [...new Set(this.annuaireMedecins.map(m => m.lib_spec))];
                console.log(`📋 Spécialités disponibles: ${specialites.slice(0, 15).join(', ')}...`);
            } else {
                console.warn('⚠️ Fichier annuaire non trouvé');
                this.annuaireMedecins = [];
            }
        } catch (error) {
            console.error('❌ Erreur chargement annuaire:', error);
            this.annuaireMedecins = [];
        }
    }

    verifierMedecinComplet(nom, prenom, specialite, email) {
        if (!this.annuaireMedecins || this.annuaireMedecins.length === 0) {
            return {
                existe: false,
                niveau: "aucun",
                message: "L'annuaire officiel n'est pas disponible pour le moment",
                verificationPossible: false,
                details: null,
                emailCorrespond: false,
                suggestion: "L'annuaire n'est pas disponible. Vérification manuelle requise."
            };
        }

        // Normaliser les données
        const nomNormalise = this.normaliserNom(nom);
        const prenomNormalise = this.normaliserNom(prenom);
        const emailNormalise = email.toLowerCase().trim();
        
        // Traduire la spécialité saisie en format annuaire
        let specialiteRecherche = "";
        const specialiteLower = specialite.toLowerCase();
        if (specialiteLower === "nutritionniste") {
            specialiteRecherche = "nutrition";
        } else if (specialiteLower === "allergologue") {
            specialiteRecherche = "allergologie";
        } else {
            specialiteRecherche = this.normaliserNom(specialite);
        }

        console.log(`🔍 Vérification: ${nom} ${prenom} | Saisie: "${specialite}" -> Recherche: "${specialiteRecherche}" | Email: ${email}`);

        // Recherche avec TOUS les critères (nom, prénom, spécialité, email)
        const medecinExact = this.annuaireMedecins.find(medecin => {
            const medecinNom = this.normaliserNom(medecin.nom);
            const medecinPrenom = this.normaliserNom(medecin.prenom);
            const medecinEmail = medecin.email?.toLowerCase().trim() || '';
            const medecinSpecialite = this.normaliserNom(medecin.lib_spec || '');
            
            return medecinNom === nomNormalise && 
                   medecinPrenom === prenomNormalise && 
                   medecinSpecialite === specialiteRecherche &&
                   medecinEmail === emailNormalise;
        });

        if (medecinExact) {
            console.log(`✅ Médecin trouvé (complet): ${medecinExact.nom} ${medecinExact.prenom}`);
            return {
                existe: true,
                niveau: "complet",
                message: `✅ Médecin trouvé dans l'annuaire officiel avec tous les critères`,
                verificationPossible: true,
                details: medecinExact,
                emailCorrespond: true,
                suggestion: null
            };
        }

        // Si pas trouvé avec email, vérifier si nom+prénom+spécialité existent
        const medecinSansEmail = this.annuaireMedecins.find(medecin => {
            const medecinNom = this.normaliserNom(medecin.nom);
            const medecinPrenom = this.normaliserNom(medecin.prenom);
            const medecinSpecialite = this.normaliserNom(medecin.lib_spec || '');
            
            return medecinNom === nomNormalise && 
                   medecinPrenom === prenomNormalise && 
                   medecinSpecialite === specialiteRecherche;
        });

        if (medecinSansEmail) {
            console.log(`⚠️ Médecin trouvé (sans email): ${medecinSansEmail.nom} ${medecinSansEmail.prenom}`);
            return {
                existe: false,
                niveau: "partiel",
                message: `⚠️ Le médecin ${nom} ${prenom} (${specialite}) existe dans l'annuaire mais avec un email différent.`,
                verificationPossible: true,
                details: medecinSansEmail,
                emailCorrespond: false,
                emailAttendu: medecinSansEmail.email || 'Non renseigné dans l\'annuaire',
                suggestion: `L'email officiel enregistré est ${medecinSansEmail.email || 'non disponible'}. Veuillez contacter l'Ordre des Médecins pour mettre à jour vos coordonnées.`
            };
        }

        // Vérifier si l'email correspond à un autre médecin
        const medecinParEmail = this.annuaireMedecins.find(medecin => 
            medecin.email && medecin.email.toLowerCase().trim() === emailNormalise
        );

        if (medecinParEmail) {
            console.log(`❌ Email trouvé pour un autre médecin: ${medecinParEmail.nom} ${medecinParEmail.prenom}`);
            return {
                existe: false,
                niveau: "email_seul",
                message: `❌ L'email ${email} est associé à un autre médecin dans l'annuaire: ${medecinParEmail.nom} ${medecinParEmail.prenom} (${medecinParEmail.lib_spec})`,
                verificationPossible: true,
                details: medecinParEmail,
                emailCorrespond: false,
                suggestion: "Veuillez utiliser l'email associé à votre compte officiel."
            };
        }

        console.log(`❌ Aucun médecin trouvé pour: ${nom} ${prenom} (${specialite})`);
        return {
            existe: false,
            niveau: "aucun",
            message: `❌ Aucun médecin correspondant trouvé dans l'annuaire officiel avec ces informations.`,
            verificationPossible: true,
            details: null,
            emailCorrespond: false,
            suggestion: "Veuillez vérifier l'orthographe de votre nom, prénom, spécialité, ou contacter l'Ordre des Médecins de Tunisie."
        };
    }

    normaliserNom(nom) {
        if (!nom) return '';
        return nom
            .toLowerCase()
            .normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .trim()
            .replace(/\s+/g, ' ')
            .replace(/[^a-z0-9\s]/g, '');
    }

    verifierParEmail(email) {
        if (!this.annuaireMedecins || this.annuaireMedecins.length === 0) {
            return { existe: false, verificationPossible: false, details: null };
        }

        const emailNormalise = email.toLowerCase().trim();
        const medecinTrouve = this.annuaireMedecins.find(medecin => 
            medecin.email && medecin.email.toLowerCase().trim() === emailNormalise
        );

        return {
            existe: !!medecinTrouve,
            verificationPossible: true,
            details: medecinTrouve || null
        };
    }

    getMedecinsParSpecialite(specialite) {
        if (!this.annuaireMedecins) return [];
        
        let specialiteRecherche = "";
        if (specialite.toLowerCase() === "nutritionniste") {
            specialiteRecherche = "nutrition";
        } else if (specialite.toLowerCase() === "allergologue") {
            specialiteRecherche = "allergologie";
        } else {
            specialiteRecherche = this.normaliserNom(specialite);
        }
        
        return this.annuaireMedecins.filter(medecin => 
            this.normaliserNom(medecin.lib_spec) === specialiteRecherche
        );
    }

    rechargerAnnuaire() {
        this.loadAnnuaire();
    }
}

module.exports = new MedecinVerificationService();