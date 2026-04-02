#!/usr/bin/env bash
# =============================================================
# 02 - Gerenciamento de Processos
# Objetivo: listar, monitorar e controlar processos do sistema
# =============================================================

echo "=== ps: listar processos ==="
# ps aux → todos os processos, formato detalhado
# USER PID %CPU %MEM VSZ RSS TTY STAT START TIME COMMAND
echo "Top 5 processos por CPU:"
ps aux --sort=-%cpu | head -6

echo ""
echo "Processos do usuário atual:"
ps -u "$USER" -o pid,comm,%cpu,%mem --sort=-%cpu | head -10

echo ""
echo "=== pgrep / pkill ==="
# pgrep busca PIDs por nome do processo
echo "PIDs do bash:"
pgrep bash | head -5

echo ""
echo "Existe processo 'sshd' rodando?"
if pgrep sshd > /dev/null 2>&1; then
    echo "  sim — PID(s): $(pgrep sshd | tr '\n' ' ')"
else
    echo "  não encontrado"
fi

echo ""
echo "=== kill: enviar sinais ==="
# Sinais mais usados:
# SIGTERM (15) → terminação graciosa (padrão do kill)
# SIGKILL (9)  → força terminação imediata
# SIGHUP  (1)  → reload de configuração (sem matar)
# SIGSTOP (19) → pausar processo
echo "Sinais disponíveis:"
kill -l | head -3

echo ""
echo "=== Processos em background ==="
# & coloca em background
# jobs lista processos em background do shell atual
# fg traz de volta ao foreground

echo "Iniciando processo em background..."
sleep 30 &
BG_PID=$!
echo "PID do processo em background: $BG_PID"
echo "Jobs ativos:"
jobs

# Mata o processo de background que criamos
kill "$BG_PID" 2>/dev/null
echo "Processo $BG_PID terminado"

echo ""
echo "=== wait: aguardar processo ==="
# Útil em scripts paralelos
echo "Executando 3 tarefas em paralelo:"
sleep 1 & PID1=$!
sleep 2 & PID2=$!
sleep 1 & PID3=$!

wait $PID1 && echo "  Tarefa 1 concluída"
wait $PID2 && echo "  Tarefa 2 concluída"
wait $PID3 && echo "  Tarefa 3 concluída"
echo "Todas as tarefas paralelas concluídas"

echo ""
echo "=== /proc: informações do processo ==="
# Cada processo tem um diretório em /proc/<PID>/
MY_PID=$$
echo "Informações do processo atual (PID: $MY_PID):"
echo "  Comando: $(cat /proc/$MY_PID/comm)"
echo "  Estado: $(cat /proc/$MY_PID/status | grep State)"

echo ""
echo "=== Monitoramento de processo específico ==="
function aguardar_processo {
    local NOME="$1"
    local TIMEOUT="${2:-10}"
    local ELAPSED=0

    while ! pgrep -x "$NOME" > /dev/null 2>&1; do
        if [ $ELAPSED -ge $TIMEOUT ]; then
            echo "  Timeout: $NOME não iniciou em ${TIMEOUT}s"
            return 1
        fi
        echo "  Aguardando $NOME... (${ELAPSED}s)"
        sleep 1
        ((ELAPSED++))
    done
    echo "  $NOME está rodando!"
}

echo "Verificando processo 'bash':"
aguardar_processo "bash" 3

# EXERCÍCIO:
# Escreva um script que:
# 1. Inicia 3 processos sleep em background
# 2. Aguarda todos terminarem com wait
# 3. Imprime o tempo total que levou
# Dica: use time ou $SECONDS
