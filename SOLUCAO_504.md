# Solução para Erro 504 Gateway Timeout

## Problema

O erro **504 Gateway Timeout** na porta 4200 ocorre porque:

- O **Angular Dev Server** (porta 4200) está configurado para fazer **proxy** para o **Rails Server** (porta 3000)
- O Rails Server não está rodando ou não está respondendo
- Quando o Angular tenta fazer proxy das requisições, não encontra o Rails e retorna 504

## Configuração do Proxy

O Angular está configurado para fazer proxy em `frontend/cli_to_rails_proxy.js`:

```javascript
"target": "http://localhost:3000"
```

Todas as requisições que o Angular não pode atender são encaminhadas para o Rails na porta 3000.

## Solução

### 1. Garantir que o Rails está rodando PRIMEIRO

O Rails deve iniciar ANTES do Angular, porque o Angular precisa do Rails para fazer proxy.

```bash
# Terminal 1: Iniciar Rails
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
bundle exec rails server -p 3000 -b 127.0.0.1
```

Aguarde até ver mensagens como:
```
=> Booting Puma
=> Rails 6.1.3 application starting in development
=> Run `bin/rails server --help` for more startup options
Puma starting in single mode...
* Listening on http://127.0.0.1:3000
```

### 2. Depois iniciar o Angular

```bash
# Terminal 2: Iniciar Angular
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios/frontend
NODE_OPTIONS=--openssl-legacy-provider npm run serve
```

### 3. Ou usar o script automatizado

```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
./iniciar_tudo.sh
```

Este script garante que:
- Rails inicia primeiro
- Aguarda Rails estar pronto
- Depois inicia Angular

## Verificação

### Verificar se Rails está rodando:

```bash
# Ver processo
ps aux | grep "rails server"

# Ver porta
netstat -tln | grep ":3000"
# ou
ss -tln | grep ":3000"

# Testar conexão
curl http://localhost:3000
```

### Verificar se Angular está rodando:

```bash
# Ver processo
ps aux | grep "ng serve"

# Ver porta
netstat -tln | grep ":4200"

# Testar conexão
curl http://localhost:4200
```

## Logs

Para debugar problemas:

```bash
# Log do Rails
tail -f /tmp/rails_server.log
# ou se iniciou manualmente, veja o output no terminal

# Log do Angular
tail -f /tmp/angular_serve.log
# ou se iniciou manualmente, veja o output no terminal
```

## Ordem de Inicialização (IMPORTANTE!)

1. ✅ **Rails primeiro** - Deve estar rodando e respondendo
2. ✅ **Angular depois** - Pode fazer proxy para o Rails

Se iniciar na ordem errada, você verá erros 504.

## Acesso

- **Via Rails direto**: http://localhost:3000
- **Via Angular (com proxy)**: http://localhost:4200

Ambos devem funcionar quando ambos os servidores estão rodando!

