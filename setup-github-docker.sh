#!/bin/bash

# Script de configuration pour GitHub → Docker Hub
echo "🔧 Configuration GitHub Actions → Docker Hub"

# 1. Créer la structure des dossiers
echo "📁 Création de la structure..."
mkdir -p .github/workflows

# 2. Rendre les scripts exécutables
chmod +x deploy.sh
chmod +x setup-github-docker.sh

# 3. Instructions pour les secrets
echo ""
echo "🔐 CONFIGURATION REQUISE - Secrets GitHub:"
echo ""
echo "Allez sur votre repository GitHub:"
echo "Settings → Secrets and variables → Actions → New repository secret"
echo ""
echo "Ajoutez ces secrets:"
echo "┌─────────────────────┬──────────────────────────────────────┐"
echo "│ Nom du secret       │ Valeur                               │"
echo "├─────────────────────┼──────────────────────────────────────┤"
echo "│ DOCKER_USERNAME     │ Votre nom d'utilisateur Docker Hub   │"
echo "│ DOCKER_TOKEN        │ Token d'accès Docker Hub             │"
echo "└─────────────────────┴──────────────────────────────────────┘"
echo ""

# 4. Instructions pour créer le token Docker Hub
echo "🐳 CRÉER UN TOKEN DOCKER HUB:"
echo ""
echo "1. Allez sur https://hub.docker.com/"
echo "2. Account Settings → Security → New Access Token"
echo "3. Nom: 'github-actions'"
echo "4. Permissions: Read, Write, Delete"
echo "5. Copiez le token généré"
echo ""

# 5. Vérifier la configuration Git
if git config --get user.email > /dev/null; then
    echo "✅ Configuration Git OK"
else
    echo "⚠️  Configurez Git:"
    echo "git config --global user.name 'Votre Nom'"
    echo "git config --global user.email 'votre@email.com'"
fi

echo ""
echo "🚀 Une fois les secrets configurés, utilisez:"
echo "   ./deploy.sh \"votre message de commit\""
echo ""
echo "✨ Configuration terminée!"