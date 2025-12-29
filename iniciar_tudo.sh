#!/bin/bash

# Script para iniciar Rails e Angular corretamente

set -e

PROJECT_DIR="/home/douglas/Documentos/ClubeEnvios/GPCEnvios"
cd "$PROJECT_DIR"

echo "=========================================="
echo "INICIANDO RAILS E ANGULAR"
echo "=========================================="
echo ""

# Matar processos antigos
echo "1. Finalizando processos antigos..."
pkill -9 -f "rails server" 2>/dev/null || true
pkill -9 -f "ng serve" 2>/dev/null || true
pkill -9 -f "puma" 2>/dev/null || true
sleep 2
echo "   ✅ Processos finalizados"
echo ""

# Limpar caches
echo "2. Limpando caches..."
cd "$PROJECT_DIR/frontend"
rm -rf .angular/cache node_modules/.cache tsconfig.tsbuildinfo 2>/dev/null || true
echo "   ✅ Caches limpos"
echo ""

# Iniciar Rails PRIMEIRO (importante!)
echo "3. Iniciando Rails Server (porta 3000)..."
echo "   (O Angular precisa do Rails rodando para fazer proxy)"
cd "$PROJECT_DIR"
nohup bundle exec rails server -p 3000 -b 127.0.0.1 > /tmp/rails_server.log 2>&1 &
RAILS_PID=$!
echo "   ✅ Rails iniciado (PID: $RAILS_PID)"
echo "   📝 Log: tail -f /tmp/rails_server.log"
echo ""

# Aguardar Rails iniciar (CRÍTICO!)
echo "4. Aguardando Rails iniciar completamente (20 segundos)..."
for i in {1..20}; do
    if curl -s -o /dev/null http://localhost:3000 2>/dev/null; then
        echo "   ✅ Rails está respondendo!"
        break
    fi
    sleep 1
    echo -n "."
done
echo ""
echo ""

# Verificar se Rails está rodando
if ! curl -s -o /dev/null http://localhost:3000 2>/dev/null; then
    echo "⚠️  AVISO: Rails pode não ter iniciado completamente"
    echo "   Verifique: tail -f /tmp/rails_server.log"
    echo ""
fi

# Iniciar Angular DEPOIS do Rails
echo "5. Iniciando Angular Dev Server (porta 4200)..."
cd "$PROJECT_DIR/frontend"
NODE_OPTIONS=--openssl-legacy-provider nohup npm run serve > /tmp/angular_serve.log 2>&1 &
ANGULAR_PID=$!
echo "   ✅ Angular iniciado (PID: $ANGULAR_PID)"
echo "   📝 Log: tail -f /tmp/angular_serve.log"
echo ""

# Aguardar Angular compilar
echo "6. Aguardando Angular compilar (30 segundos)..."
echo "   (Primeira compilação pode levar mais tempo)"
sleep 30
echo ""

# Status final
echo "=========================================="
echo "STATUS FINAL"
echo "=========================================="
echo ""

# Verificar processos
if ps -p $RAILS_PID > /dev/null 2>&1; then
    echo "✅ Rails Server: RODANDO (PID: $RAILS_PID)"
else
    echo "❌ Rails Server: PARADO"
fi

if ps -p $ANGULAR_PID > /dev/null 2>&1; then
    echo "✅ Angular Dev Server: RODANDO (PID: $ANGULAR_PID)"
else
    echo "❌ Angular Dev Server: PARADO"
fi

echo ""

# Verificar portas
echo "Portas:"
if netstat -tln 2>/dev/null | grep -q ":3000" || ss -tln 2>/dev/null | grep -q ":3000"; then
    echo "  ✅ Porta 3000 (Rails): EM USO"
else
    echo "  ❌ Porta 3000 (Rails): NÃO EM USO"
fi

if netstat -tln 2>/dev/null | grep -q ":4200" || ss -tln 2>/dev/null | grep -q ":4200"; then
    echo "  ✅ Porta 4200 (Angular): EM USO"
else
    echo "  ❌ Porta 4200 (Angular): NÃO EM USO"
fi

echo ""

# Testar conexões
echo "Testes HTTP:"
RAILS_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 2>/dev/null || echo "000")
ANGULAR_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:4200 2>/dev/null || echo "000")

if [ "$RAILS_CODE" != "000" ] && [ "$RAILS_CODE" != "" ]; then
    echo "  ✅ Rails (3000): HTTP $RAILS_CODE"
else
    echo "  ❌ Rails (3000): Não responde"
fi

if [ "$ANGULAR_CODE" != "000" ] && [ "$ANGULAR_CODE" != "" ]; then
    echo "  ✅ Angular (4200): HTTP $ANGULAR_CODE"
else
    echo "  ❌ Angular (4200): Não responde"
fi

echo ""
echo "=========================================="
echo "ACESSAR A APLICAÇÃO"
echo "=========================================="
echo ""
echo "  🌐 Via Rails:   http://localhost:3000"
echo "  🌐 Via Angular: http://localhost:4200 (com proxy para Rails)"
echo ""
echo "=========================================="
echo "IMPORTANTE"
echo "=========================================="
echo ""
echo "O Angular faz PROXY para o Rails na porta 3000."
echo "Se você ver erro 504, significa que o Rails não está rodando!"
echo ""
echo "Verifique os logs:"
echo "  tail -f /tmp/rails_server.log"
echo "  tail -f /tmp/angular_serve.log"
echo ""
echo "=========================================="
echo "PARAR OS SERVIDORES"
echo "=========================================="
echo ""
echo "  kill $RAILS_PID $ANGULAR_PID"
echo "  ou"
echo "  pkill -f 'rails server'"
echo "  pkill -f 'ng serve'"
echo ""

