#!/usr/bin/env bash
# =============================================================
# 03 - Cron e Agendamento de Tarefas
# Objetivo: automatizar tarefas recorrentes com cron
# =============================================================

echo "=== Sintaxe do crontab ==="
cat <<'EOF'
# ┌─────────── minuto (0-59)
# │ ┌───────── hora (0-23)
# │ │ ┌─────── dia do mês (1-31)
# │ │ │ ┌───── mês (1-12)
# │ │ │ │ ┌─── dia da semana (0-7, 0 e 7 = domingo)
# │ │ │ │ │
# * * * * *  comando

Exemplos:
  0 2 * * *          → todo dia às 02:00
  */15 * * * *       → a cada 15 minutos
  0 9 * * 1-5        → 09:00 de segunda a sexta
  0 0 1 * *          → meia-noite do primeiro dia do mês
  0 */4 * * *        → a cada 4 horas
  30 23 * * 0        → 23:30 de domingo
  @reboot            → na inicialização do sistema
  @daily             → uma vez por dia (00:00)
  @weekly            → uma vez por semana
  @monthly           → uma vez por mês
EOF

echo ""
echo "=== crontab: gerenciar tarefas ==="
echo "Comandos:"
echo "  crontab -l          → listar crons do usuário atual"
echo "  crontab -e          → editar crons"
echo "  crontab -r          → remover TODOS os crons (cuidado!)"
echo "  sudo crontab -u www-data -l  → crons de outro usuário"

echo ""
echo "Crons do usuário atual:"
crontab -l 2>/dev/null || echo "  (nenhum cron configurado)"

echo ""
echo "=== Crons do sistema ==="
echo "Diretórios de cron do sistema:"
for DIR in /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly; do
    COUNT=$(ls "$DIR" 2>/dev/null | wc -l)
    echo "  $DIR: $COUNT scripts"
done

echo ""
echo "=== Boas práticas para cron ==="
cat <<'EOF'
1. SEMPRE use caminhos absolutos em cron:
   /usr/bin/python3 /opt/scripts/backup.py

2. Redirecione saída para log:
   0 2 * * * /opt/scripts/backup.sh >> /var/log/backup.log 2>&1

3. Use MAILTO= para controlar notificações de email:
   MAILTO=""              → desabilita emails
   MAILTO=admin@empresa   → envia para email específico

4. Trave execuções paralelas com flock:
   * * * * * flock -n /tmp/meu-script.lock /opt/scripts/meu-script.sh

5. Teste scripts manualmente antes de agendar!
EOF

echo ""
echo "=== Adicionar cron via script (sem crontab -e) ==="
function adicionar_cron {
    local EXPRESSAO="$1"
    local COMANDO="$2"
    local NOVA_ENTRADA="$EXPRESSAO $COMANDO"

    # Verifica se já existe
    if crontab -l 2>/dev/null | grep -qF "$COMANDO"; then
        echo "  Cron já existe para: $COMANDO"
        return 0
    fi

    # Adiciona sem sobrescrever os existentes
    (crontab -l 2>/dev/null; echo "$NOVA_ENTRADA") | crontab -
    echo "  Cron adicionado: $NOVA_ENTRADA"
}

echo "Simulando adição de cron (apenas exibindo):"
echo "  Comando: adicionar_cron '0 2 * * *' '/opt/scripts/backup.sh >> /var/log/backup.log 2>&1'"

echo ""
echo "=== systemd timers: alternativa ao cron ==="
echo "Vantagens dos systemd timers:"
echo "  - Integrado ao journald (logs centralizados)"
echo "  - Pode depender de outros serviços"
echo "  - Mais flexível para intervalos"
echo ""
echo "  systemctl list-timers --all  → listar todos os timers"
systemctl list-timers --no-pager 2>/dev/null | head -8

# EXERCÍCIO:
# Crie um script chamado backup-diario.sh que:
# 1. Compacta o diretório /home/usuario/documentos em um tar.gz
# 2. Nomeia o arquivo com a data: backup_YYYYMMDD.tar.gz
# 3. Salva em /tmp/backups/
# 4. Remove backups com mais de 7 dias
# Depois escreva a linha de crontab para executá-lo todo dia às 03:00
