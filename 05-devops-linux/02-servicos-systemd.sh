#!/usr/bin/env bash
# =============================================================
# 02 - Serviços com systemd
# Objetivo: gerenciar serviços do sistema (start/stop/status/logs)
# =============================================================

echo "=== systemctl: comandos essenciais ==="
echo ""
echo "Comandos de controle (requerem sudo):"
echo "  sudo systemctl start   <serviço>   # inicia"
echo "  sudo systemctl stop    <serviço>   # para"
echo "  sudo systemctl restart <serviço>   # reinicia"
echo "  sudo systemctl reload  <serviço>   # recarrega config sem matar"
echo "  sudo systemctl enable  <serviço>   # habilita na inicialização"
echo "  sudo systemctl disable <serviço>   # desabilita na inicialização"

echo ""
echo "=== systemctl status ==="
echo "Status de serviços comuns do sistema:"
for SERVICO in ssh cron systemd-resolved; do
    STATUS=$(systemctl is-active "$SERVICO" 2>/dev/null)
    ENABLED=$(systemctl is-enabled "$SERVICO" 2>/dev/null)
    printf "  %-25s ativo=%-10s inicialização=%s\n" "$SERVICO" "$STATUS" "$ENABLED"
done

echo ""
echo "=== Listar serviços ==="
echo "Serviços em execução (primeiros 10):"
systemctl list-units --type=service --state=running --no-legend | head -10 | awk '{print "  " $1, $4}'

echo ""
echo "Serviços com falha:"
FALHOS=$(systemctl list-units --type=service --state=failed --no-legend 2>/dev/null | wc -l)
echo "  Total de serviços com falha: $FALHOS"
systemctl list-units --type=service --state=failed --no-legend 2>/dev/null | awk '{print "  [FAIL] " $1}' | head -5

echo ""
echo "=== journalctl: logs do systemd ==="
echo "Últimas 5 linhas do log do sistema:"
journalctl -n 5 --no-pager 2>/dev/null

echo ""
echo "Comandos úteis de journalctl:"
echo "  journalctl -u nginx                   # logs de serviço específico"
echo "  journalctl -u nginx -f                # follow (tempo real)"
echo "  journalctl -u nginx --since '1 hour ago'"
echo "  journalctl -u nginx --since '2026-03-26'"
echo "  journalctl -p err -n 20               # apenas erros, últimos 20"
echo "  journalctl --disk-usage               # espaço usado pelos logs"

echo ""
echo "=== Verificação de saúde de serviços ==="
function verificar_servico {
    local SERVICO="$1"
    local STATUS
    STATUS=$(systemctl is-active "$SERVICO" 2>/dev/null)

    case "$STATUS" in
        "active")   echo "  [OK]      $SERVICO está rodando" ;;
        "inactive") echo "  [STOPPED] $SERVICO está parado" ;;
        "failed")   echo "  [FAILED]  $SERVICO falhou — verificar logs!" ;;
        *)          echo "  [UNKNOWN] $SERVICO: status=$STATUS" ;;
    esac
}

echo "Health check de serviços:"
for S in ssh cron rsyslog systemd-journald; do
    verificar_servico "$S"
done

echo ""
echo "=== Criar um serviço systemd (template) ==="
cat <<'UNIT_EOF'
# /etc/systemd/system/meu-app.service
[Unit]
Description=Meu Aplicativo
After=network.target

[Service]
Type=simple
User=deploy
WorkingDirectory=/opt/meu-app
ExecStart=/opt/meu-app/start.sh
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
UNIT_EOF

echo ""
echo "Após criar o arquivo .service:"
echo "  sudo systemctl daemon-reload"
echo "  sudo systemctl enable meu-app"
echo "  sudo systemctl start meu-app"

# EXERCÍCIO:
# Escreva uma função que:
# 1. Recebe um nome de serviço como argumento
# 2. Verifica se está ativo
# 3. Se não estiver, tenta reiniciar com systemctl restart
# 4. Verifica novamente e reporta sucesso ou falha
