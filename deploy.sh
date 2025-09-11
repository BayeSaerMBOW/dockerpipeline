#!/bin/bash

# Script de déploiement automatique
# Usage: ./deploy.sh "message de commit"

set -e  # Arrêter en cas d'erreur

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonction d'affichage coloré
print_step() {
    echo -e "${BLUE}🔄 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Vérifications initiales
if [ -z "$1" ]; then
    print_error "Message de commit requis!"
    echo "Usage: $0 \"votre message de commit\""
    exit 1
fi

COMMIT_MESSAGE="$1"

print_step "Début du déploiement automatique..."

# 1. Vérifier que nous sommes dans un repo git
if [ ! -d ".git" ]; then
    print_error "Ce n'est pas un repository Git!"
    exit 1
fi

# 2. Vérifier les fichiers requis
if [ ! -f "Dockerfile" ]; then
    print_error "Dockerfile manquant!"
    exit 1
fi

if [ ! -f ".github/workflows/docker-deploy.yml" ]; then
    print_warning "Workflow GitHub Actions manquant!"
    echo "Créez le fichier .github/workflows/docker-deploy.yml"
fi

# 3. Tester l'application localement
print_step "Test de l'application..."
if command -v npm &> /dev/null; then
    if [ -f "package.json" ]; then
        npm test --if-present
        print_success "Tests passés avec succès"
    fi
else
    print_warning "npm non trouvé, tests ignorés"
fi

# 4. Ajouter tous les fichiers modifiés
print_step "Ajout des fichiers modifiés..."
git add .

# 5. Vérifier s'il y a des changements
if git diff --staged --quiet; then
    print_warning "Aucun changement détecté!"
    exit 0
fi

# 6. Commit des changements
print_step "Commit des changements..."
git commit -m "$COMMIT_MESSAGE"
print_success "Commit créé: $COMMIT_MESSAGE"

# 7. Push vers GitHub
print_step "Push vers GitHub..."
BRANCH=$(git branch --show-current)
git push origin "$BRANCH"
print_success "Push réussi vers la branche: $BRANCH"

# 8. Afficher les informations de déploiement
print_step "Informations de déploiement:"
echo "📋 Branche: $BRANCH"
echo "💬 Message: $COMMIT_MESSAGE"
echo "🔗 Repository: $(git config --get remote.origin.url)"

# 9. Afficher le lien vers GitHub Actions
REPO_URL=$(git config --get remote.origin.url | sed 's/\.git$//')
if [[ $REPO_URL == https://github.com/* ]]; then
    ACTIONS_URL="${REPO_URL}/actions"
    echo "🚀 Suivre le déploiement: $ACTIONS_URL"
fi

print_success "Déploiement initié! GitHub Actions va maintenant:"
echo "  1. 🔨 Builder l'image Docker"
echo "  2. 🧪 Exécuter les tests"
echo "  3. 📤 Pusher vers Docker Hub"
echo "  4. 🏷️  Taguer automatiquement"

print_step "Déploiement terminé! ✨"