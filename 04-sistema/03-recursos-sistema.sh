#!/usr/bin/env bash
# =============================================================
# 03 - Recursos do Sistema
# Objetivo: monitorar CPU, memória, disco e rede
# =============================================================

echo "=== df: uso de disco ==="
# -h human-readable, -T mostra tipo do filesystem
echo "Uso dos filesystems montados:"
df -h | grep -v "tmpfs\|devtmpfs\|udev" | head -10

echo ""
echo "Apenas a partição raiz:"
df -h / | awk 'NR==2 {print "Disco /: " $3 " usados de " $2 " (" $5 " cheio)"}'

echo ""
echo "=== du: uso de disco por diretório ==="
# -h human-readable, -s sumário, --max-depth profundidade
echo "10 maiores diretórios em /var:"
du -h /var --max-depth=1 2>/dev/null | sort -rh | head -10

echo ""
echo "Tamanho dos logs do sistema:"
du -sh /var/log 2>/dev/null

echo ""
echo "=== free: uso de memória ==="
# -h human-readable, -m em megabytes
echo "Uso de memória:"
free -h

echo ""
# Extraindo métricas específicas
MEM_TOTAL=$(free -m | awk '/^Mem:/ {print $2}')
MEM_USADA=$(free -m | awk '/^Mem:/ {print $3}')
MEM_PCT=$(( MEM_USADA * 100 / MEM_TOTAL ))
echo "Resumo: ${MEM_USADA}MB usados de ${MEM_TOTAL}MB (${MEM_PCT}%)"

echo ""
echo "=== uptime: tempo ligado e carga ==="
uptime
echo ""
# Load average: últimos 1, 5 e 15 minutos
# Valores ideais: < número de CPUs
LOAD=$(uptime | awk '{print $NF}')
CPUS=$(nproc)
echo "CPUs disponíveis: $CPUS"
echo "Load average (15min): $LOAD"

echo ""
echo "=== /proc/cpuinfo: informações da CPU ==="
echo "CPUs físicas: $(grep -c '^processor' /proc/cpuinfo)"
echo "Modelo: $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)"

echo ""
echo "=== vmstat: estatísticas do sistema ==="
echo "Snapshot de vmstat:"
vmstat 1 1

echo ""
echo "=== Verificação de saúde do sistema ==="
# Padrão DevOps: health check automatizado
function check_disk {
    local THRESHOLD=${1:-80}
    local STATUS=0

    while IFS= read -r LINE; do
        local PCT=$(echo "$LINE" | awk '{print $5}' | tr -d '%')
        local MOUNT=$(echo "$LINE" | awk '{print $6}')

        if [ "$PCT" -gt "$THRESHOLD" ] 2>/dev/null; then
            echo "  [WARN] $MOUNT está em ${PCT}% (limite: ${THRESHOLD}%)"
            STATUS=1
        else
            echo "  [OK]   $MOUNT está em ${PCT}%"
        fi
    done < <(df -h | awk 'NR>1 && $1~/^\/dev/ {print}')

    return $STATUS
}

echo "Health check de disco (limite 80%):"
check_disk 80

# EXERCÍCIO:
# Crie uma função check_memory que:
# 1. Verifica o % de memória usada
# 2. Se > 85%, imprime [WARN] e retorna 1
# 3. Se <= 85%, imprime [OK] e retorna 0
# Use: free -m e awk para calcular o percentual
