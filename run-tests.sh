#!/usr/bin/env bash
# run-tests.sh : exécute les tests unitaires (Angular ou Spring Boot/Gradle)
# et place les rapports JUnit XML dans test-results/
set -euo pipefail
export NG_CLI_ANALYTICS=false
export CI=true

RESULTS_DIR="test-results"

log()  { echo "[run-tests] $*"; }
fail() { echo "[run-tests] ERREUR : $*" >&2; exit 1; }

# 1. Nettoyage des artefacts précédents
log "Nettoyage des anciens résultats..."
rm -rf "$RESULTS_DIR"
mkdir -p "$RESULTS_DIR"

# 2. Détection du type de projet
if [[ -f "package.json" && -f "angular.json" ]]; then
  PROJECT_TYPE="angular"
elif [[ -f "gradlew" && ( -f "build.gradle" || -f "build.gradle.kts" ) ]]; then
  PROJECT_TYPE="gradle"
else
  fail "Type de projet non reconnu (ni Angular, ni Gradle)."
fi
log "Projet détecté : $PROJECT_TYPE"

# 3. Exécution des tests
case "$PROJECT_TYPE" in
  angular)
    command -v node >/dev/null || fail "node n'est pas installé."
    command -v npm  >/dev/null || fail "npm n'est pas installé."
    [[ -d node_modules ]] || { log "Installation des dépendances (npm ci)..."; npm ci --cache .npm --prefer-offline; }

    log "Lancement des tests Angular..."
    npm test   # karma.conf.js : outputDir = test-results
    ;;

  gradle)
    command -v java >/dev/null || fail "java n'est pas installé."
    chmod +x ./gradlew

    log "Lancement des tests Gradle..."
    ./gradlew clean test

    # Gradle écrit dans build/test-results/test : on copie vers test-results/
    cp build/test-results/test/*.xml "$RESULTS_DIR"/ \
      || fail "Aucun rapport JUnit trouvé dans build/test-results/test."
    ;;
esac

# 4. Vérification qu'un rapport a bien été produit
# (Karma crée un sous-dossier par navigateur, d'où le find récursif)
if [[ -z "$(find "$RESULTS_DIR" -name '*.xml' -print -quit)" ]]; then
  fail "Aucun rapport JUnit XML dans $RESULTS_DIR/."
fi

log "Tests terminés avec succès. Rapports dans $RESULTS_DIR/."