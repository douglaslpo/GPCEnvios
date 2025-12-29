#!/bin/bash

echo "=========================================="
echo "DIAGNÓSTICO DO AMBIENTE OPENPROJECT"
echo "=========================================="
echo ""

echo "1. VERIFICANDO PROCESSOS..."
RAILS_PID=$(ps aux | grep "[r]ails server" | awk '{print $2}')
PUMA_PID=$(ps aux | grep "[p]uma" | awk '{print $2}')
ANGULAR_PID=$(ps aux | grep "[n]g serve" | awk '{print $2}')

if [ -n "$RAILS_PID" ]; then
    echo "  ✅ Rails Server rodando (PID: $RAILS_PID)"
else
    echo "  ❌ Rails Server NÃO está rodando"
fi

if [ -n "$PUMA_PID" ]; then
    echo "  ✅ Puma rodando (PID: $PUMA_PID)"
else
    echo "  ❌ Puma NÃO está rodando"
fi

if [ -n "$ANGULAR_PID" ]; then
    echo "  ✅ Angular Dev Server rodando (PID: $ANGULAR_PID)"
else
    echo "  ❌ Angular Dev Server NÃO está rodando"
fi

echo ""
echo "2. VERIFICANDO PORTAS..."
if netstat -tln 2>/dev/null | grep -q ":3000" || ss -tln 2>/dev/null | grep -q ":3000"; then
    echo "  ✅ Porta 3000 está em uso (Rails)"
else
    echo "  ❌ Porta 3000 NÃO está em uso"
fi

if netstat -tln 2>/dev/null | grep -q ":4200" || ss -tln 2>/dev/null | grep -q ":4200"; then
    echo "  ✅ Porta 4200 está em uso (Angular)"
else
    echo "  ❌ Porta 4200 NÃO está em uso"
fi

echo ""
echo "3. TESTANDO CONEXÕES HTTP..."
HTTP_CODE_3000=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 2>/dev/null || echo "000")
HTTP_CODE_4200=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:4200 2>/dev/null || echo "000")

if [ "$HTTP_CODE_3000" != "000" ] && [ "$HTTP_CODE_3000" != "" ]; then
    echo "  ✅ Rails respondendo na porta 3000 (HTTP $HTTP_CODE_3000)"
else
    echo "  ❌ Rails NÃO responde na porta 3000"
fi

if [ "$HTTP_CODE_4200" != "000" ] && [ "$HTTP_CODE_4200" != "" ]; then
    echo "  ✅ Angular respondendo na porta 4200 (HTTP $HTTP_CODE_4200)"
else
    echo "  ❌ Angular NÃO responde na porta 4200"
fi

echo ""
echo "4. VERIFICANDO AMBIENTE..."
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
echo "  Ruby: $(ruby --version 2>&1)"
echo "  Rails: $(./bin/rails --version 2>&1 | head -1)"
cd frontend
echo "  Node: $(node --version 2>&1)"
echo "  npm: $(npm --version 2>&1)"

echo ""
echo "5. VERIFICANDO LOGS..."
if [ -f /home/douglas/Documentos/ClubeEnvios/GPCEnvios/log/development.log ]; then
    echo "  ✅ Log Rails existe"
    echo "  Últimas linhas do log Rails:"
    tail -3 /home/douglas/Documentos/ClubeEnvios/GPCEnvios/log/development.log 2>/dev/null | sed 's/^/    /'
else
    echo "  ❌ Log Rails NÃO existe"
fi

if [ -f /tmp/angular_serve.log ]; then
    echo "  ✅ Log Angular existe"
    echo "  Últimas linhas do log Angular:"
    tail -3 /tmp/angular_serve.log 2>/dev/null | sed 's/^/    /'
else
    echo "  ⚠️  Log Angular NÃO existe"
fi

echo ""
echo "=========================================="
echo "RECOMENDAÇÕES:"
echo "=========================================="

if [ -z "$RAILS_PID" ] && [ -z "$PUMA_PID" ]; then
    echo "  → Iniciar Rails: cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios && bundle exec rails server -p 3000"
fi

if [ -z "$ANGULAR_PID" ]; then
    echo "  → Iniciar Angular: cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios/frontend && NODE_OPTIONS=--openssl-legacy-provider npm run serve"
fi

if [ -n "$RAILS_PID" ] && [ -n "$ANGULAR_PID" ]; then
    echo "  ✅ Ambos os servidores parecem estar rodando!"
    echo "  → Acesse: http://localhost:3000 (via Rails) ou http://localhost:4200 (via Angular proxy)"
fi

echo ""

