#!/bin/bash

# Script de diagnostic pour pipeline Docker
echo "🔍 DIAGNOSTIC COMPLET - DOCKER PIPELINE"
echo "======================================="

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_section() {
    echo -e "\n${BLUE}$1${NC}"
    echo "$(printf '=%.0s' {1..50})"
}

print_ok() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_section "1. STRUCTURE DES FICHIERS"

# Vérifier les fichiers requis
if [ -f "Dockerfile" ]; then
    print_ok "Dockerfile présent"
    echo "   Contenu clé:"
    grep -E "FROM|EXPOSE|CMD|ENTRYPOINT" Dockerfile | head -5 | sed 's/^/     /'
else
    print_error "Dockerfile manquant!"
fi

if [ -f ".github/workflows/docker-deploy.yml" ]; then
    print_ok "Workflow GitHub Actions présent"
    echo "   Triggers configurés:"
    grep -A 5 "on:" .github/workflows/docker-deploy.yml | grep -E "push|branches" | sed 's/^/     /'
else
    print_error "Workflow manquant!"
fi

if [ -f "package.json" ]; then
    print_ok "package.json présent"
    if [ -f "index.js" ]; then
        print_ok "Point d'entrée index.js présent"
    else
        print_warning "index.js manquant - vérifiez le point d'entrée"
    fi
else
    print_warning "package.json manquant"
fi

print_section "2. CONFIGURATION GIT"

# Info Git
REPO_URL=$(git config --get remote.origin.url 2>/dev/null || echo "Non configuré")
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "Non détecté")
LAST_COMMIT=$(git log -1 --oneline 2>/dev/null || echo "Aucun commit")

print_info "Repository: $REPO_URL"
print_info "Branche actuelle: $CURRENT_BRANCH"
print_info "Dernier commit: $LAST_COMMIT"

if [[ $REPO_URL == *"github.com"* ]]; then
    CLEAN_REPO=$(echo $REPO_URL | sed 's/\.git$//')
    ACTIONS_URL="$CLEAN_REPO/actions"
    print_info "Actions GitHub: $ACTIONS_URL"
else
    print_warning "URL GitHub non détectée"
fi

print_section "3. TEST DE BUILD DOCKER LOCAL"

if command -v docker &> /dev/null; then
    print_info "Docker installé - Test de build local..."
    
    if docker build -t test-bayesaer-debug . > build.log 2>&1; then
        print_ok "Build Docker local RÉUSSI"
        
        # Test de run
        print_info "Test de démarrage du container..."
        if timeout 10s docker run --rm -d --name test-container -p 3001:3000 test-bayesaer-debug > /dev/null 2>&1; then
            print_ok "Container démarre correctement"
            docker stop test-container > /dev/null 2>&1
        else
            print_warning "Container ne démarre pas correctement"
        fi
        
        # Nettoyer
        docker rmi test-bayesaer-debug > /dev/null 2>&1
        rm -f build.log
    else
        print_error "Build Docker local ÉCHOUÉ"
        echo "Erreurs de build:"
        cat build.log | tail -10 | sed 's/^/     /'
        rm -f build.log
    fi
else
    print_warning "Docker non installé localement"
fi

print_section "4. ANALYSE DU WORKFLOW GITHUB ACTIONS"

if [ -f ".github/workflows/docker-deploy.yml" ]; then
    # Vérifier les secrets utilisés
    if grep -q "DOCKER_USERNAME" .github/workflows/docker-deploy.yml; then
        print_ok "Secret DOCKER_USERNAME référencé"
    else
        print_error "Secret DOCKER_USERNAME manquant"
    fi
    
    if grep -q "DOCKER_TOKEN" .github/workflows/docker-deploy.yml; then
        print_ok "Secret DOCKER_TOKEN référencé"
    else
        print_error "Secret DOCKER_TOKEN manquant"
    fi
    
    # Vérifier la configuration de push
    if grep -q "push: true" .github/workflows/docker-deploy.yml; then
        print_ok "Push activé dans le workflow"
    elif grep -q "push:" .github/workflows/docker-deploy.yml; then
        print_warning "Push configuré mais vérifiez la condition"
        grep -A 2 -B 2 "push:" .github/workflows/docker-deploy.yml | sed 's/^/     /'
    else
        print_error "Configuration push non trouvée"
    fi
    
    # Vérifier le nom de l'image
    if grep -q "bayesaermbow" .github/workflows/docker-deploy.yml; then
        print_ok "Username bayesaermbow configuré"
    else
        print_warning "Username bayesaermbow non trouvé dans le workflow"
    fi
fi

print_section "5. INSTRUCTIONS DE RÉSOLUTION"

echo -e "${YELLOW}📋 CHECKLIST DE RÉSOLUTION:${NC}"
echo ""
echo "1. 🔐 Vérifiez vos secrets GitHub:"
echo "   → Allez sur: $CLEAN_REPO/settings/secrets/actions"
echo "   → DOCKER_USERNAME = bayesaermbow"
echo "   → DOCKER_TOKEN = [token valide non révoqué]"
echo ""
echo "2. 🐳 Vérifiez Docker Hub:"
echo "   → Repository doit exister: https://hub.docker.com/r/bayesaermbow/dockerpipeline"
echo "   → Si inexistant: Create Repository → dockerpipeline"
echo ""
echo "3. 🔍 Vérifiez les logs GitHub Actions:"
echo "   → $ACTIONS_URL"
echo "   → Regardez le dernier workflow run"
echo "   → Cherchez les erreurs dans les étapes"
echo ""
echo "4. 🧪 Test manuel Docker Hub:"
echo "   → docker login docker.io"
echo "   → Username: bayesaermbow"
echo "   → Password: [votre token]"
echo "   → docker build -t bayesaermbow/dockerpipeline:manual ."
echo "   → docker push bayesaermbow/dockerpipeline:manual"
echo ""

print_section "6. PROCHAINES ÉTAPES"

echo "Si le build local fonctionne mais pas sur GitHub Actions:"
echo "1. 🔄 Vérifiez les secrets GitHub"
echo "2. 📋 Consultez les logs détaillés des Actions"
echo "3. 🐳 Créez le repository Docker Hub si inexistant"
echo ""
echo "Pour tester maintenant:"
echo "1. ./deploy.sh \"Test diagnostic pipeline\""
echo "2. Consultez: $ACTIONS_URL"
echo ""

print_info "Diagnostic terminé! Consultez les Actions GitHub pour les détails."