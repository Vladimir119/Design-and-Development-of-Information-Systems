#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
test -f .env || { echo 'Сначала заполните .env по примеру'; exit 1; }
grep -qE '^POSTGRES_PASSWORD=.+' .env || { echo 'Нужен пароль БД'; exit 1; }
if ! kind get clusters | grep -qx lab4; then
    kind create cluster --name lab4 --config kind.yml --image kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a
fi
docker build -t lab4-app:1.0 app
kind load docker-image lab4-app:1.0 --name lab4
k() { kubectl --context kind-lab4 "$@"; }
k create namespace lab4 --dry-run=client -o yaml | k apply -f -
k -n lab4 create secret generic database --from-env-file=.env --dry-run=client -o yaml | k apply -f -
k -n lab4 create configmap db-init --from-file=init.sql --dry-run=client -o yaml | k apply -f -
k -n lab4 create configmap nginx-config --from-file=default.conf=nginx.conf --dry-run=client -o yaml | k apply -f -
k -n lab4 apply -f resources.yml
k -n lab4 rollout status statefulset/db --timeout=300s
k -n lab4 rollout restart deployment/app deployment/nginx
k -n lab4 rollout status deployment/app --timeout=180s
k -n lab4 rollout status deployment/nginx --timeout=180s
curl -fsS localhost:8080/health
