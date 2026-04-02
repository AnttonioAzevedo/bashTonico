#!/usr/bin/env bash
# =============================================================
# 04 - SSH e Comandos Remotos
# Objetivo: gerenciar conexões SSH e executar comandos remotamente
# =============================================================

echo "=== SSH: conceitos básicos ==="
echo ""
echo "Conectar a um servidor:"
echo "  ssh usuario@servidor"
echo "  ssh -p 2222 usuario@servidor       # porta customizada"
echo "  ssh -i ~/.ssh/minha_chave usuario@servidor  # chave específica"

echo ""
echo "=== ssh-keygen: criar par de chaves ==="
echo "Gerando nova chave SSH (Ed25519 — recomendado):"
echo "  ssh-keygen -t ed25519 -C 'tony@empresa.com'"
echo ""
echo "Opções comuns:"
echo "  -t ed25519      → algoritmo Ed25519 (mais seguro e rápido)"
echo "  -t rsa -b 4096  → RSA 4096 bits (compatibilidade legada)"
echo "  -C 'comentario' → identificação da chave"
echo "  -f ~/.ssh/nome  → nome do arquivo de saída"

echo ""
echo "=== Chaves existentes ==="
if ls ~/.ssh/*.pub 2>/dev/null | head -3; then
    echo ""
    echo "Conteúdo da chave pública (para copiar ao servidor):"
    cat ~/.ssh/*.pub 2>/dev/null | head -2 | cut -c1-60
    echo "..."
else
    echo "(Nenhuma chave pública encontrada em ~/.ssh/)"
fi

echo ""
echo "=== ssh-copy-id: copiar chave pública ==="
echo "  ssh-copy-id usuario@servidor"
echo "  # Isso adiciona sua chave pública em ~/.ssh/authorized_keys no servidor"
echo "  # Após isso, login sem senha!"

echo ""
echo "=== Executar comandos remotamente ==="
echo "Exemplos (não executados — servidor fictício):"
echo '  ssh usuario@servidor "uptime"'
echo '  ssh usuario@servidor "df -h / | tail -1"'
echo '  ssh usuario@servidor "sudo systemctl restart nginx"'

echo ""
echo "=== scp: copiar arquivos ==="
echo "  scp arquivo.txt usuario@servidor:/destino/"
echo "  scp -r /pasta/ usuario@servidor:/destino/"
echo "  scp usuario@servidor:/arquivo.txt ./local/"
echo "  scp -P 2222 arquivo.txt usuario@servidor:/destino/  # porta custom"

echo ""
echo "=== rsync: sincronização de arquivos ==="
echo "Preferir rsync ao scp para pastas (incremental, mais eficiente):"
echo '  rsync -avz /local/ usuario@servidor:/remoto/'
echo '  rsync -avz --delete /local/ usuario@servidor:/remoto/  # sincroniza deletados'
echo '  rsync -avz -e "ssh -p 2222" /local/ usuario@servidor:/remoto/'

echo ""
echo "=== ~/.ssh/config: simplificar conexões ==="
cat <<'EOF'
# Exemplo de ~/.ssh/config
Host prod-web
    HostName 203.0.113.10
    User deploy
    IdentityFile ~/.ssh/prod_ed25519
    Port 22

Host staging
    HostName 203.0.113.20
    User deploy
    IdentityFile ~/.ssh/staging_ed25519

# Depois basta: ssh prod-web
# Em vez de: ssh -i ~/.ssh/prod_ed25519 deploy@203.0.113.10
EOF

echo ""
echo "=== Script de deploy via SSH ==="
function deploy_remoto {
    local HOST="$1"
    local USUARIO="${2:-deploy}"
    local APP_DIR="${3:-/opt/app}"

    echo "Iniciando deploy em $HOST..."

    # Verifica conectividade antes de tentar
    if ! ssh -o ConnectTimeout=5 -o BatchMode=yes "$USUARIO@$HOST" exit 2>/dev/null; then
        echo "  [ERRO] Não foi possível conectar em $HOST"
        return 1
    fi

    # Executa deploy
    ssh "$USUARIO@$HOST" bash <<REMOTE
        cd $APP_DIR
        git pull origin main
        echo "Deploy concluído em \$(hostname) às \$(date)"
REMOTE
}

echo "Função deploy_remoto definida (use com: deploy_remoto servidor usuario /opt/app)"

# EXERCÍCIO:
# Crie um script que:
# 1. Recebe lista de servidores como argumentos
# 2. Para cada servidor, verifica se o SSH está respondendo (nc -z host 22)
# 3. Imprime um relatório: [OK] ou [FAIL] para cada servidor
