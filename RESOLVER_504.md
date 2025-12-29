# 🔴 ERRO 504 - Solução Definitiva

## Problema
O erro 504 Gateway Timeout na porta 4200 acontece porque o **Rails não está rodando** na porta 3000.

O Angular faz proxy para o Rails, então se o Rails não estiver rodando, o Angular retorna 504.

## ✅ Solução Passo a Passo

### 1. Abra DOIS terminais

### 2. Terminal 1 - Inicie o RAILS PRIMEIRO

```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios
bundle exec rails server -p 3000
```

**IMPORTANTE:** Aguarde até ver estas mensagens:
```
=> Booting Puma
=> Rails 6.1.3 application starting in development
* Listening on http://127.0.0.1:3000
```

**NÃO feche este terminal!** Deixe ele rodando.

### 3. Terminal 2 - Depois inicie o ANGULAR

**APENAS DEPOIS** que o Rails estiver rodando (ver mensagem "Listening"), abra outro terminal:

```bash
cd /home/douglas/Documentos/ClubeEnvios/GPCEnvios/frontend
NODE_OPTIONS=--openssl-legacy-provider npm run serve
```

Aguarde a compilação do Angular terminar.

### 4. Verificar se está funcionando

Em um terceiro terminal ou no navegador:

```bash
# Verificar Rails
curl http://localhost:3000
# Deve retornar HTML

# Verificar Angular  
curl http://localhost:4200
# Deve retornar HTML
```

Ou acesse no navegador:
- http://localhost:3000 (Rails direto)
- http://localhost:4200 (Angular com proxy)

## 🔍 Como Verificar se Rails está Rodando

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

Se nenhum desses comandos mostrar o Rails rodando, **ele não está rodando** e precisa ser iniciado.

## ❌ Erros Comuns

1. **Iniciar Angular antes do Rails** → Erro 504
   - ✅ **Solução:** Sempre inicie Rails primeiro

2. **Rails não inicia completamente** → Verifique os logs
   - ✅ **Solução:** Veja o terminal onde iniciou o Rails ou:
     ```bash
     tail -f log/development.log
     ```

3. **Porta 3000 já em uso** → Outro processo está usando
   - ✅ **Solução:** 
     ```bash
     # Ver o que está usando a porta
     lsof -i :3000
     # ou
     netstat -tlnp | grep :3000
     
     # Matar o processo se necessário
     pkill -f "rails server"
     ```

## 📝 Ordem Correta (IMPORTANTE!)

1. ✅ **Rails primeiro** → Deve estar rodando e respondendo
2. ✅ **Angular depois** → Pode fazer proxy para o Rails

## 🛑 Parar os Servidores

Pressione `Ctrl+C` nos terminais onde estão rodando, ou:

```bash
pkill -f "rails server"
pkill -f "ng serve"
```

## 📞 Ver Logs

```bash
# Rails
tail -f log/development.log

# Angular (se iniciado com nohup)
tail -f /tmp/angular.log
```

