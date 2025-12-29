# Como Iniciar os Servidores OpenProject

## Status Atual

Os servidores foram iniciados em background. Verifique o status com:

```bash
# Ver processos
ps aux | grep -E "rails|ng serve"

# Ver portas
netstat -tln | grep -E ":(3000|4200)"
# ou
ss -tln | grep -E ":(3000|4200)"

# Ver logs
tail -f /tmp/rails_server.log
tail -f /tmp/angular_serve.log
```

## Método Recomendado: Foreman

Se você tem o Foreman instalado:

```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
foreman start -f Procfile.dev
```

Isso inicia:
- Rails server na porta 3000
- Angular dev server na porta 4200  
- Background worker

## Método Manual

### Terminal 1 - Rails Backend
```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
bundle exec rails server -p 3000 -b 127.0.0.1
```

### Terminal 2 - Angular Frontend
```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios/frontend
NODE_OPTIONS=--openssl-legacy-provider npm run serve
```

## Verificar se Está Funcionando

```bash
# Rails
curl http://localhost:3000

# Angular
curl http://localhost:4200
```

## Acessar a Aplicação

- Via Rails: http://localhost:3000
- Via Angular (com hot reload): http://localhost:4200

## Parar os Servidores

```bash
# Se usado Foreman: Ctrl+C

# Se manual: Ctrl+C em cada terminal

# Ou matar processos:
pkill -f "rails server"
pkill -f "ng serve"
```

