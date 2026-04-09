@echo off
echo ===========================================
echo  MongoDB Docker Setup for AllergoCare
echo ===========================================
echo.

echo Vérification de Docker...
where docker >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Docker n'est pas installé.
    echo.
    echo 📥 Téléchargez Docker Desktop depuis:
    echo https://www.docker.com/products/docker-desktop
    echo.
    pause
    exit /b 1
)

echo ✅ Docker est installé.

echo.
echo Vérification si MongoDB container existe déjà...
docker ps -a --filter "name=mongodb" --format "table {{.Names}}\t{{.Status}}" | findstr mongodb >nul
if %errorlevel% equ 0 (
    echo ✅ Container MongoDB existe déjà.
    echo Démarrage du container...
    docker start mongodb
    goto :test_connection
)

echo.
echo Création et démarrage du container MongoDB...
docker run -d --name mongodb -p 27017:27017 -v mongodb_data:/data/db mongo:latest

if %errorlevel% neq 0 (
    echo ❌ Erreur lors de la création du container.
    pause
    exit /b 1
)

echo ✅ Container MongoDB créé et démarré.

:test_connection
echo.
echo Attente que MongoDB soit prêt...
timeout /t 5 /nobreak >nul

echo Test de connexion...
docker exec mongodb mongo --eval "db.runCommand('ping')" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ Connexion MongoDB réussie !
) else (
    echo ⚠️  MongoDB n'est pas encore prêt. Patientez...
    timeout /t 5 /nobreak >nul
    docker exec mongodb mongo --eval "db.runCommand('ping')" >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✅ Connexion MongoDB réussie !
    ) else (
        echo ❌ Problème de connexion. Vérifiez avec: docker logs mongodb
    )
)

echo.
echo ===========================================
echo  Configuration Docker terminée !
echo ===========================================
echo.
echo MongoDB est accessible sur: mongodb://localhost:27017
echo.
echo Commandes utiles:
echo - Voir les logs: docker logs mongodb
echo - Arrêter: docker stop mongodb
echo - Redémarrer: docker start mongodb
echo - Supprimer: docker rm -f mongodb
echo.
pause