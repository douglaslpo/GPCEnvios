#!/bin/bash

# Script para iniciar os servidores OpenProject

set -e

echo "=========================================="
echo "INICIANDO SERVIDORES OPENPROJECT"
echo "=========================================="
echo ""

# Diretório do projeto
PROJECT_DIR="/home/douglas/Documentos/ClubeEnvios/GPCEnvios"
cd "$PROJECT_DIR"

# Função para verificar se uma porta está em uso
check_port() {
    local port=$1
    if netstat -tln 2>/dev/null | grep -q ":$port " || ss -tln 2>/dev/null | grep -q ":$port "; then
        return 0
    else
        return 1
    fi
}

# Matar processos antigos se existirem
echo "1. Limpando processos antigos..."
pkill -f "rails server" 2>/dev/null || true
pkill -f "ng serve" 2>/dev/null || true
pkill -f "puma" 2>/dev/null || true
sleep 2
echo "   ✅ Processos antigos finalizados"
echo ""

# Limpar cache do Angular
echo "2. Limpando cache do Angular..."
cd "$PROJECT_DIR/frontend"
rm -rf .angular/cache node_modules/.cache tsconfig.tsbuildinfo 2>/dev/null || true
echo "   ✅ Cache limpo"
echo ""

# Verificar se as portas estão livres
if check_port 3000; then
    echo "⚠️  AVISO: Porta 3000 já está em uso!"
    echo "   Você pode querer parar o processo que está usando essa porta primeiro."
    read -p "   Continuar mesmo assim? (s/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        exit 1
    fi
fi

if check_port 4200; then
    echo "⚠️  AVISO: Porta 4200 já está em uso!"
    echo "   Você pode querer parar o processo que está usando essa porta primeiro."
    read -p "   Continuar mesmo assim? (s/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        exit 1
    fi
fi

# Iniciar Rails Server
echo "3. Iniciando Rails Server (porta 3000)..."
cd "$PROJECT_DIR"
nohup bundle exec rails server -p 3000 -b 127.0.0.1 > /tmp/rails_server.log 2>&1 &
RAILS_PID=$!
echo "   ✅ Rails Server iniciado (PID: $RAILS_PID)"
echo "   📝 Log: tail -f /tmp/rails_server.log"
echo ""

# Aguardar Rails iniciar
echo "4. Aguardando Rails iniciar (15 segundos)..."
sleep 15

# Verificar se Rails está respondendo
if curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 2>/dev/null | grep -q "200\|302\|301"; then
    echo "   ✅ Rails está respondendo!"
else
    echo "   ⏳ Rails ainda está iniciando (isso é normal)"
fi
echo ""

# Iniciar Angular Dev Server
echo "5. Iniciando Angular Dev Server (porta 4200)..."
cd "$PROJECT_DIR/frontend"
NODE_OPTIONS=--openssl-legacy-provider nohup npm run serve > /tmp/angular_serve.log 2>&1 &
ANGULAR_PID=$!
echo "   ✅ Angular Dev Server iniciado (PID: $ANGULAR_PID)"
echo "   📝 Log: tail -f /tmp/angular_serve.log"
echo ""

# Aguardar Angular compilar
echo "6. Aguardando Angular compilar (30 segundos)..."
echo "   (A primeira compilação pode levar mais tempo)"
sleep 30
echo ""

# Status final
echo "=========================================="
echo "STATUS FINAL"
echo "=========================================="
echo ""

# Verificar processos
if ps -p $RAILS_PID > /dev/null 2>&1; then
    echo "✅ Rails Server está rodando (PID: $RAILS_PID)"
else
    echo "❌ Rails Server não está mais rodando (verifique /tmp/rails_server.log)"
fi

if ps -p $ANGULAR_PID > /dev/null 2>&1; then
    echo "✅ Angular Dev Server está rodando (PID: $ANGULAR_PID)"
else
    echo "❌ Angular Dev Server não está mais rodando (verifique /tmp/angular_serve.log)"
fi

echo ""
echo "Portas:"
if check_port 3000; then
    echo "  ✅ Porta 3000 está em uso"
else
    echo "  ❌ Porta 3000 NÃO está em uso"
fi

if check_port 4200; then
    echo "  ✅ Porta 4200 está em uso"
else
    echo "  ❌ Porta 4200 NÃO está em uso"
fi

echo ""
echo "=========================================="
echo "ACESSAR A APLICAÇÃO"
echo "=========================================="
echo ""
echo "  🌐 Rails: http://localhost:3000"
echo "  🌐 Angular (hot reload): http://localhost:4200"
echo ""
echo "=========================================="
echo "VERIFICAR LOGS"
echo "=========================================="
echo ""
echo "  Rails:   tail -f /tmp/rails_server.log"
echo "  Angular: tail -f /tmp/angular_serve.log"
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

