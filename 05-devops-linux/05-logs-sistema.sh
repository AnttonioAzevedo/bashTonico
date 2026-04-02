#!/usr/bin/env bash
# =============================================================
# 05 - Logs do Sistema
# Objetivo: ler, filtrar e analisar logs em ambientes Linux
# =============================================================

LOG_FILE="$(dirname "$0")/../ex.log"

echo "=== Logs do sistema Linux ==="
echo ""
echo "Arquivos de log importantes:"
echo "  /var/log/syslog      → log geral do sistema (Debian/Ubuntu)"
echo "  /var/log/messages    → log geral (RHEL/CentOS)"
echo "  /var/log/auth.log    → tentativas de autenticação"
echo "  /var/log/kern.log    → mensagens do kernel"
echo "  /var/log/nginx/      → logs do Nginx"
echo "  /var/log/postgresql/ → logs do PostgreSQL"
echo "  journald             → logs centralizados do systemd"

echo ""
echo "=== journalctl: logs do systemd ==="
echo "Últimas 10 mensagens do sistema:"
journalctl -n 10 --no-pager 2>/dev/null | head -15

echo ""
echo "Filtrando por prioridade:"
echo "  journalctl -p err        → apenas erros"
echo "  journalctl -p warning    → warnings e acima"
echo "  journalctl -p info       → info e acima"

echo ""
echo "Filtrando por tempo:"
journalctl --since "1 hour ago" --no-pager 2>/dev/null | wc -l | xargs echo "Entradas na última hora:"

echo ""
echo "=== Analisando o ex.log (JSON estruturado) ==="
if [ -f "$LOG_FILE" ]; then
    TOTAL=$(wc -l < "$LOG_FILE")
    echo "Total de entradas: $TOTAL"
    echo ""

    echo "Distribuição por nível:"
    grep -o '"level":"[^"]*"' "$LOG_FILE" \
        | sed 's/"level"://g; s/"//g' \
        | sort | uniq -c | sort -rn \
        | awk '{printf "  %-10s %5d (%.1f%%)\n", $2, $1, $1*100/'"$TOTAL"'}'

    echo ""
    echo "Primeiras mensagens de warn:"
    grep '"level":"warn"' "$LOG_FILE" \
        | grep -o '"msg":"[^"]*"' \
        | sed 's/"msg"://g; s/"//g' \
        | head -5 \
        | while read -r MSG; do
            echo "  [WARN] $MSG"
          done
fi

echo ""
echo "=== tail -f: monitorar log em tempo real ==="
echo "Uso: tail -f /var/log/syslog"
echo "Uso: tail -f /var/log/nginx/access.log | grep '500'"
echo ""
echo "Monitorar múltiplos arquivos:"
echo "  tail -f /var/log/nginx/error.log /var/log/syslog"

echo ""
echo "=== logrotate: rotação automática de logs ==="
echo "Configuração típica em /etc/logrotate.d/meu-app:"
cat <<'EOF'
/var/log/meu-app/*.log {
    daily           # rotaciona diariamente
    missingok       # não falha se log não existe
    rotate 14       # mantém 14 dias
    compress        # comprime logs antigos (gzip)
    delaycompress   # não comprime o último rotacionado
    notifempty      # não rotaciona se vazio
    create 0644 www-data www-data
    postrotate
        systemctl reload meu-app > /dev/null 2>&1 || true
    endscript
}
EOF

echo ""
echo "=== Script de análise de logs ==="
function analisar_log {
    local ARQUIVO="$1"
    local NIVEL="${2:-error}"

    if [ ! -f "$ARQUIVO" ]; then
        echo "Arquivo não encontrado: $ARQUIVO"
        return 1
    fi

    echo "=== Análise: $ARQUIVO ==="
    echo "Total de linhas: $(wc -l < "$ARQUIVO")"
    echo "Tamanho: $(du -sh "$ARQUIVO" | cut -f1)"
    echo "Última modificação: $(stat -c %y "$ARQUIVO" | cut -d. -f1)"
    echo ""
    echo "Contagem de '$NIVEL':"
    grep -ic "$NIVEL" "$ARQUIVO" || echo "  0"
}

echo "Analisando ex.log:"
analisar_log "$LOG_FILE" "warn"

# EXERCÍCIO:
# Crie um script que monitora um arquivo de log e:
# 1. Imprime novas linhas à medida que chegam (tail -f)
# 2. Destaca linhas de erro em UPPERCASE
# 3. Conta o total de erros e imprime a cada 10 novas linhas
