@echo off
echo ===========================================
echo  MongoDB Local Setup for AllergoCare
echo ===========================================
echo.

echo Étape 1: Vérification de MongoDB...
where mongod >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ MongoDB n'est pas installé.
    echo.
    echo 📥 Téléchargez MongoDB depuis:
    echo https://www.mongodb.com/try/download/community
    echo.
    echo Sélectionnez:
    echo - Version: Latest stable
    echo - OS: Windows
    echo - Package: MSI
    echo.
    pause
    exit /b 1
) else (
    echo ✅ MongoDB est installé.
)

echo.
echo Étape 2: Création du dossier de données...
if not exist "C:\data\db" (
    mkdir "C:\data\db" 2>nul
    if %errorlevel% neq 0 (
        echo ❌ Impossible de créer C:\data\db
        echo Essayez de créer le dossier manuellement ou exécutez en tant qu'administrateur.
        pause
        exit /b 1
    )
    echo ✅ Dossier C:\data\db créé.
) else (
    echo ✅ Dossier C:\data\db existe déjà.
)

echo.
echo Étape 3: Démarrage de MongoDB...
echo MongoDB va démarrer en arrière-plan.
echo Pour arrêter MongoDB plus tard, fermez cette fenêtre ou utilisez Ctrl+C.
echo.
echo Démarrage de MongoDB...
start "MongoDB" mongod --dbpath "C:\data\db"

echo.
echo ✅ MongoDB devrait maintenant être accessible sur mongodb://localhost:27017
echo.
echo Test de connexion...
timeout /t 3 /nobreak >nul
mongo --eval "db.runCommand('ping')" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ Connexion MongoDB réussie !
) else (
    echo ⚠️  MongoDB démarre... Patientez quelques secondes.
)

echo.
echo ===========================================
echo  Configuration terminée !
echo ===========================================
echo.
echo Vous pouvez maintenant :
echo 1. Garder cette fenêtre ouverte (MongoDB tourne)
echo 2. Démarrer votre serveur Node.js dans une autre fenêtre
echo.
echo Pour arrêter MongoDB : fermez cette fenêtre
echo.
pause