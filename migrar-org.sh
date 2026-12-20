#!/bin/bash
# Uso: bash migrar-org.sh <org>
set -e
ORG="$1"
cd ~/workspace/produtos-digitais/go-links
# 1) Atualiza destinos das landings para a org
sed -i "s|https://paulosouzainfo.github.io/lucro-por-hora/|https://$ORG.github.io/lucro-por-hora/|; s|https://paulosouzainfo.github.io/semana-barata/|https://$ORG.github.io/semana-barata/|; s|https://paulosouzainfo.github.io/nao-caia-no-golpe/|https://$ORG.github.io/nao-caia-no-golpe/|; s|https://paulosouzainfo.github.io/confianca-para-trabalhar/|https://$ORG.github.io/confianca-para-trabalhar/|" */index.html index.html
# 2) Cria repo go na org e publica
gh repo create "$ORG/go" --public --description "Links curtos oficiais (redirects com UTM)" 2>/dev/null || true
git remote remove org 2>/dev/null || true
git remote add org "https://github.com/$ORG/go.git"
git add -A && git commit -m "Links go/ na organizacao neutra $ORG" && git push org main
gh api "repos/$ORG/go/pages" -X POST -f 'source[branch]=main' -f 'source[path]=/' >/dev/null 2>&1 || true
# 3) Transfere as landings para a org
for r in lucro-por-hora semana-barata nao-caia-no-golpe confianca-para-trabalhar; do
  gh api "repos/paulosouzainfo/$r/transfer" -X POST -f "new_owner=$ORG" --jq .full_name || echo "TRANSFER_FAIL $r"
done
echo MIGRACAO_ORG_OK
