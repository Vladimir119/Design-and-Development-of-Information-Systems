#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
printf 'POSTGRES_DB=lab2\nPOSTGRES_USER=lab2\nPOSTGRES_PASSWORD=%s\n' "$(openssl rand -hex 24)" > .env
trap 'kind delete cluster --name lab4' EXIT
bash deploy.sh
before=$(curl -fsS localhost:8080/ | python3 -c 'import json,sys; print(json.load(sys.stdin)["visits"])')
kubectl --context kind-lab4 -n lab4 delete pod db-0
kubectl --context kind-lab4 -n lab4 rollout status statefulset/db --timeout=180s
for i in {1..30}; do curl -fsS localhost:8080/health && break; sleep 2; done
after=$(curl -fsS localhost:8080/ | python3 -c 'import json,sys; print(json.load(sys.stdin)["visits"])')
test "$after" -eq "$((before+1))"
mkdir -p screenshots
{ kubectl --context kind-lab4 -n lab4 get pods,svc,pvc; curl -i localhost:8080/health; echo; echo "Visits before: $before; after: $after"; } > screenshots/check.txt
python3 -c 'from pathlib import Path; import html; p=Path("screenshots"); (p/"check.html").write_text("<meta charset=utf-8><h1>Lab 4 Kubernetes</h1><pre>"+html.escape((p/"check.txt").read_text())+"</pre>")'
google-chrome --headless --no-sandbox --disable-gpu --window-size=1600,900 --screenshot="$PWD/screenshots/status.png" "file://$PWD/screenshots/check.html"
google-chrome --headless --no-sandbox --disable-gpu --window-size=1000,600 --screenshot="$PWD/screenshots/health.png" http://localhost:8080/health
