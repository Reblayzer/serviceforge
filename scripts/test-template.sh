#!/usr/bin/env bash
# Template check: install the sfservice template, scaffold a service with a
# non-default name and port, build it, and confirm the parameters were
# substituted. Cleans up the installed template on exit.
set -euo pipefail

TEMPLATE_DIR="${1:-templates/service}"
WORK="$(mktemp -d)"
NAME="Payments"
PORT="9090"
NAMESPACE="platform-apps"

cleanup() {
  dotnet new uninstall "$(pwd)/$TEMPLATE_DIR" >/dev/null 2>&1 || true
  rm -rf "$WORK"
}
trap cleanup EXIT

echo "==> installing template from $TEMPLATE_DIR"
dotnet new install "./$TEMPLATE_DIR" --force >/dev/null

echo "==> scaffolding $NAME on port $PORT in namespace $NAMESPACE"
dotnet new sfservice -n "$NAME" -o "$WORK/$NAME" --port "$PORT" --namespace "$NAMESPACE" >/dev/null

echo "==> asserting parameter substitution"
grep -q "const string ServiceName = \"$NAME\"" "$WORK/$NAME/Program.cs" \
  || { echo "FAIL: service name not substituted"; exit 1; }
grep -q "EXPOSE $PORT" "$WORK/$NAME/Dockerfile" \
  || { echo "FAIL: port not substituted"; exit 1; }
test -f "$WORK/$NAME/$NAME.csproj" \
  || { echo "FAIL: project file not renamed"; exit 1; }
grep -q "name: payments" "$WORK/$NAME/k8s/deployment.yaml" \
  || { echo "FAIL: k8s app name not kebab-cased"; exit 1; }
grep -q "namespace: $NAMESPACE" "$WORK/$NAME/k8s/deployment.yaml" \
  || { echo "FAIL: k8s namespace not substituted"; exit 1; }
grep -q "containerPort: $PORT" "$WORK/$NAME/k8s/deployment.yaml" \
  || { echo "FAIL: k8s containerPort not substituted"; exit 1; }

echo "==> building the generated service"
dotnet build -c Release "$WORK/$NAME/$NAME.csproj" >/dev/null

echo "PASS: template installs, scaffolds, substitutes, and builds"
