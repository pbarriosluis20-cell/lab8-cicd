#!/usr/bin/env bash
# Laboratorio Modulo 8 - Configuracion de Pipeline de CI/CD
# Ejecutar en AWS CloudShell (us-east-2):  bash lab8.sh
set -euo pipefail
export AWS_REGION=us-east-2
export PATH="$HOME/bin:$PATH"
cd "$(dirname "$0")"
REPO=lab8-cicd

# GitHub CLI (ya quedo instalado y autenticado en el parcial; si no, se instala)
if ! command -v gh >/dev/null; then
  mkdir -p ~/bin && cd /tmp
  U=$(curl -s https://api.github.com/repos/cli/cli/releases/latest | grep -o 'https://[^"]*linux_amd64.tar.gz' | head -1)
  curl -sL "$U" | tar xz && cp gh_*/bin/gh ~/bin/ && cd - >/dev/null
fi
gh auth status >/dev/null 2>&1 || { echo "Primero ejecuta: gh auth login --web --scopes workflow"; exit 1; }
GH_USER=$(gh api user -q .login)
echo "Usuario de GitHub: $GH_USER"

echo "== 1. Infraestructura con CloudFormation (ECR, red, ECS, rol OIDC) =="
OIDC=$(aws iam list-open-id-connect-providers \
  --query "OpenIDConnectProviderList[?contains(Arn,'token.actions.githubusercontent.com')].Arn" --output text)
CREAR=true; [ -n "$OIDC" ] && CREAR=false
aws cloudformation deploy --stack-name lab8-cicd --template-file infra/lab8.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides GitHubOwner="$GH_USER" GitHubRepo=$REPO CreateGitHubOIDCProvider=$CREAR
ROL=$(aws cloudformation describe-stacks --stack-name lab8-cicd \
  --query "Stacks[0].Outputs[?OutputKey=='RolGitHubActions'].OutputValue" --output text)

echo "== 2. Repositorio en GitHub y variable con el rol de AWS =="
gh repo view "$GH_USER/$REPO" >/dev/null 2>&1 || \
  gh repo create $REPO --public --description "Programacion V - Modulo 8: pipeline CI/CD con GitHub Actions, ECR y ECS"
gh variable set AWS_ROLE_ARN -R "$GH_USER/$REPO" -b "$ROL"

echo "== 3. Subir el codigo: esto dispara el pipeline =="
rm -rf .git && git init -q -b main && git add . && \
  git commit -qm "Lab 8: app, Dockerfile y pipeline CI/CD"
git remote add origin "https://github.com/$GH_USER/$REPO.git"
git push -u origin main --force
sleep 15
RUN=$(gh run list -R "$GH_USER/$REPO" -L1 --json databaseId -q '.[0].databaseId')
echo "Siguiendo el pipeline (tarda unos 4-6 minutos)..."
gh run watch "$RUN" -R "$GH_USER/$REPO" --exit-status && echo "PIPELINE OK"
echo "Ver en el navegador: https://github.com/$GH_USER/$REPO/actions/runs/$RUN"
