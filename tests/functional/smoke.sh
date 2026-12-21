#!/bin/sh
# Tests fonctionnels du backend WaitLess AI déployé (lecture seule : aucune donnée créée ni modifiée)
# Variables attendues : BASE_URL, ADMIN_EMAIL, ADMIN_PASSWORD
set -eu

BASE_URL="${BASE_URL:-http://localhost:8081}"
ECHECS=0

verifier() { # verifier <nom du scénario> <code attendu> <code obtenu>
    if [ "$2" = "$3" ]; then
        echo "OK     - $1 (HTTP $3)"
    else
        echo "ECHEC  - $1 (attendu $2, obtenu $3)"
        ECHECS=$((ECHECS + 1))
    fi
}

# Attente du démarrage de l'application (jusqu'à 3 minutes)
echo "Attente du backend sur $BASE_URL ..."
i=0
until [ "$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/api/admin/statistics" || true)" = "401" ]; do
    i=$((i + 1))
    if [ "$i" -ge 60 ]; then echo "Le backend ne répond pas"; exit 1; fi
    sleep 3
done
echo "Backend démarré."

# Scénario 1 : une route protégée refuse l'accès sans token
CODE=$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/api/admin/statistics")
verifier "Scénario 1 : accès admin sans token refusé" 401 "$CODE"

# Scénario 2 : l'administrateur se connecte et reçoit un token JWT
REPONSE=$(curl -s -w '\n%{http_code}' -H 'Content-Type: application/json' \
    -d "{\"email\":\"$ADMIN_EMAIL\",\"motDePasse\":\"$ADMIN_PASSWORD\"}" "$BASE_URL/api/auth/login")
CODE=$(printf '%s\n' "$REPONSE" | tail -n 1)
TOKEN=$(printf '%s\n' "$REPONSE" | head -n 1 | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
verifier "Scénario 2 : connexion de l'administrateur" 200 "$CODE"
[ -n "$TOKEN" ] && echo "       token JWT reçu" || { echo "ECHEC  - aucun token reçu"; ECHECS=$((ECHECS + 1)); }

# Scénario 3 : avec le token, l'administrateur accède aux statistiques
CODE=$(curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $TOKEN" "$BASE_URL/api/admin/statistics")
verifier "Scénario 3 : accès admin avec token" 200 "$CODE"

# Scénario 4 : un mauvais mot de passe est refusé
CODE=$(curl -s -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' \
    -d "{\"email\":\"$ADMIN_EMAIL\",\"motDePasse\":\"mauvais-mot-de-passe\"}" "$BASE_URL/api/auth/login")
verifier "Scénario 4 : connexion avec mauvais mot de passe refusée" 401 "$CODE"

if [ "$ECHECS" -gt 0 ]; then
    echo "$ECHECS scénario(s) en échec"
    exit 1
fi
echo "Tous les scénarios fonctionnels sont réussis."
