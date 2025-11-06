#!/usr/bin/env bash
set -euo pipefail
BASE="/opt/infra-template"
CONFIG="$BASE/config.env"

if [ ! -f "$CONFIG" ]; then
  echo "ERROR: $CONFIG not found. Copy config.env.template -> config.env and edit values."
  exit 1
fi

# load minimal variables
# shellcheck disable=SC1091
source "$CONFIG"

echo "Creating host folders..."
sudo mkdir -p "${HOST_WEBROOT}" "${HOST_BACKEND_CONFIG}"
sudo chown $(whoami):$(whoami) "${HOST_WEBROOT}" "${HOST_BACKEND_CONFIG}"

echo "Ensure docker network exists: ${WEB_NETWORK_NAME:-web}"
docker network create "${WEB_NETWORK_NAME:-web}" || true

echo "Prepare Traefik acme file..."
cd "$BASE/traefik"
if [ ! -f acme.json ]; then
  sudo touch acme.json
  sudo chmod 600 acme.json
  echo "Created acme.json (chmod 600)"
fi

echo "Starting Traefik..."
docker compose up -d

echo ""
echo "Traefik should be running. Check logs with: docker logs traefik --tail 200"
echo ""
echo "To register runners (recommended: use registration token per repo):"
echo "  # generate temp token for repo (run locally or on server with GH_PAT in env):"
echo "  TOKEN=$(curl -s -X POST -H "Authorization: token <GH_PAT>" https://api.github.com/repos/<ORG>/<REPO>/actions/runners/registration-token | jq -r .token)"
echo "  export GITHUB_RUNNER_PAT="$TOKEN""
echo "  docker compose -f $BASE/github-runners.yml up -d runner-frontend"
echo "  # generate another token for backend repo and start backend runner"
echo "  unset GITHUB_RUNNER_PAT"
echo ""
echo "Bootstrap finished."
