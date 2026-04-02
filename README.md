# Bash Scripting para DevOps

Repositório de aprendizado de bash scripting do zero ao nível DevOps.
10 semanas, 40+ scripts, foco prático.

## Roadmap — 10 Semanas

| Semana | Módulo | Tópicos |
|--------|--------|---------|
| 1 | `01-fundamentos/` | Hello world, variáveis, parâmetros, expansões, input |
| 2 | `02-controle-fluxo/` | Condicionais, case, for, while, funções |
| 3 | `03-io-texto/` | Redirecionamento, pipes, grep, sed, awk, cut/sort/uniq |
| 4 | `04-sistema/` | find, processos, recursos, datas, arrays |
| 5 | `05-devops-linux/` | Permissões, systemd, cron, SSH, logs do sistema |
| 6 | `06-devops-docker/` | Docker CLI, Compose, limpeza, health checks |
| 7 | `07-devops-cloud/` | AWS CLI, S3, EC2, variáveis e secrets |
| 8 | `08-devops-cicd/` | Git hooks, build pipeline, testes, deploy |
| 9 | `09-boas-praticas/` | Error handling, logging, debug, segurança |
| 10 | `10-projetos/` | Backup, monitoramento, deploy Docker, análise de logs, CI local |

## Estrutura

```
bash/
├── 01-fundamentos/          # Semana 1: Alicerces
├── 02-controle-fluxo/       # Semana 2: Lógica
├── 03-io-texto/             # Semana 3: I/O e texto
├── 04-sistema/              # Semana 4: Administração
├── 05-devops-linux/         # Semana 5: Linux para DevOps
├── 06-devops-docker/        # Semana 6: Docker
├── 07-devops-cloud/         # Semana 7: Cloud (AWS)
├── 08-devops-cicd/          # Semana 8: CI/CD
├── 09-boas-praticas/        # Semana 9: Padrões profissionais
├── 10-projetos/             # Semana 10: Projetos reais
└── ex.log                   # Log de exemplo para prática
```

## Como Usar

```bash
# Verificar sintaxe sem executar
bash -n script.sh

# Executar com trace (ver cada passo)
bash -x script.sh

# Executar normalmente
./script.sh

# Tornar executável
chmod +x script.sh
```

## Pipeline CI Local

Valide todo o repositório antes de um push:

```bash
bash 10-projetos/05-pipeline-ci-local.sh
```

## Pré-requisitos

- bash 4.0+
- Para semanas 6-8: docker, docker compose
- Para semana 7: aws cli (`pip install awscli`)
- Para análise estática: shellcheck (`apt install shellcheck` ou `brew install shellcheck`)

## Por Onde Começar

```bash
# 1. Entre na semana 1
cd 01-fundamentos/

# 2. Leia o primeiro script antes de rodar
cat 01-hello-world.sh

# 3. Execute
bash 01-hello-world.sh

# 4. Quando quiser entender o que está acontecendo passo a passo
bash -x 01-hello-world.sh

# 5. Siga em ordem: 01 → 02 → 03 → 04 → 05, depois próximo módulo
```

Fluxo por script:
1. Leia os comentários primeiro
2. Execute e observe a saída
3. Modifique valores e re-execute
4. Complete os exercícios no final do script
5. Dúvidas: `man bash` ou `help <comando>`

## Progresso Sugerido

Siga os módulos em ordem — cada um depende do anterior:

```
01-fundamentos → 02-controle-fluxo → 03-io-texto → 04-sistema
→ 05-devops-linux → 06-devops-docker → 07-devops-cloud
→ 08-devops-cicd → 09-boas-praticas → 10-projetos
```
