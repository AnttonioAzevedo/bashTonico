#!/usr/bin/env bash
# =============================================================
# 04 - Data e Hora
# Objetivo: formatar, calcular e usar timestamps em scripts
# =============================================================

echo "=== date: formatos comuns ==="
echo "Data atual:              $(date)"
echo "Formato ISO 8601:        $(date -Iseconds)"
echo "Para nome de arquivo:    $(date +%Y%m%d_%H%M%S)"
echo "Data simples:            $(date +%Y-%m-%d)"
echo "Hora simples:            $(date +%H:%M:%S)"
echo "Timestamp Unix (epoch):  $(date +%s)"
echo "Apenas o ano:            $(date +%Y)"
echo "Dia da semana:           $(date +%A)"
echo "Mês por extenso:         $(date +%B)"

echo ""
echo "=== Formato personalizado para logs ==="
LOG_TIMESTAMP=$(date '+[%Y-%m-%d %H:%M:%S]')
echo "$LOG_TIMESTAMP Deploy iniciado"
echo "$LOG_TIMESTAMP Verificando dependências..."

echo ""
echo "=== Calculando datas ==="
# date -d permite aritmética de datas
echo "Datas relativas:"
echo "  Ontem:        $(date -d 'yesterday' +%Y-%m-%d)"
echo "  7 dias atrás: $(date -d '7 days ago' +%Y-%m-%d)"
echo "  Amanhã:       $(date -d 'tomorrow' +%Y-%m-%d)"
echo "  +30 dias:     $(date -d '+30 days' +%Y-%m-%d)"

echo ""
echo "=== Medindo tempo de execução ==="
# $SECONDS = segundos desde o início do script
echo "Medindo com \$SECONDS:"
INICIO=$SECONDS
sleep 2
DURACAO=$((SECONDS - INICIO))
echo "  Levou: ${DURACAO}s"

echo ""
# time command — para comandos específicos
echo "Medindo com time:"
{ time sleep 1; } 2>&1 | grep real

echo ""
echo "=== Timestamp Unix em cálculos ==="
AGORA=$(date +%s)
SETE_DIAS_ATRAS=$((AGORA - 7 * 24 * 3600))
DATA_LIMITE=$(date -d "@$SETE_DIAS_ATRAS" +%Y-%m-%d)
echo "Data de 7 dias atrás: $DATA_LIMITE"

# Diferença entre duas datas
DATA1=$(date -d "2026-01-01" +%s)
DATA2=$(date -d "2026-03-26" +%s)
DIFF_DIAS=$(( (DATA2 - DATA1) / 86400 ))
echo "Dias entre 01/01/2026 e 26/03/2026: $DIFF_DIAS dias"

echo ""
echo "=== Nomes de arquivo com timestamp ==="
# Padrão comum em backups e logs
BACKUP_NAME="backup_$(date +%Y%m%d_%H%M%S).tar.gz"
LOG_NAME="deploy_$(date +%Y-%m-%d).log"
echo "Nome de backup: $BACKUP_NAME"
echo "Nome de log: $LOG_NAME"

echo ""
echo "=== Expiração e verificação de data ==="
function arquivo_expirado {
    local ARQUIVO="$1"
    local DIAS_MAX="${2:-7}"

    if [ ! -f "$ARQUIVO" ]; then
        echo "Arquivo não encontrado: $ARQUIVO"
        return 1
    fi

    local MTIME=$(stat -c %Y "$ARQUIVO")
    local AGORA=$(date +%s)
    local DIAS_VELHOS=$(( (AGORA - MTIME) / 86400 ))

    if [ $DIAS_VELHOS -gt $DIAS_MAX ]; then
        echo "  EXPIRADO: $ARQUIVO tem $DIAS_VELHOS dias (limite: $DIAS_MAX)"
        return 0
    else
        echo "  OK: $ARQUIVO tem $DIAS_VELHOS dias"
        return 1
    fi
}

echo "Verificando idade de arquivos:"
arquivo_expirado "/etc/hostname" 9999

# EXERCÍCIO:
# Crie um script que verifica se uma data passada como argumento ($1)
# no formato YYYY-MM-DD está no passado ou no futuro.
# Imprima: "Data X está no passado/futuro (N dias de diferença)"
