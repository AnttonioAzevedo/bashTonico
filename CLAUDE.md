# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Bash scripting training repository — zero to DevOps level over 10 weeks, 40+ scripts, practical focus. The user is actively learning and wants to reach intermediate/DevOps proficiency.

## Structure

10 weekly modules, each with 5 focused scripts:

| Module | Topic |
|--------|-------|
| `01-fundamentos/` | Hello world, variables, parameters, expansions, input |
| `02-controle-fluxo/` | Conditionals, case, for, while, functions |
| `03-io-texto/` | Redirection, pipes, grep, sed, awk, cut/sort/uniq |
| `04-sistema/` | find, processes, resources, dates, arrays |
| `05-devops-linux/` | Permissions, systemd, cron, SSH, system logs |
| `06-devops-docker/` | Docker CLI, Compose, cleanup, health checks |
| `07-devops-cloud/` | AWS CLI, S3, EC2, env vars and secrets |
| `08-devops-cicd/` | Git hooks, build pipeline, tests, deploy |
| `09-boas-praticas/` | Error handling, logging, debug, security |
| `10-projetos/` | Backup, monitoring, Docker deploy, log analyzer, local CI |

`ex.log` — sample log file used throughout exercises.

## Common Commands

```bash
# Syntax check without executing
bash -n script.sh

# Execute with trace (step-by-step)
bash -x script.sh

# Run normally
./script.sh

# Make executable
chmod +x script.sh

# Validate entire repo (run before push)
bash 10-projetos/05-pipeline-ci-local.sh
```

## Prerequisites

- bash 4.0+
- Weeks 6–8: `docker`, `docker compose`
- Week 7: `aws cli` (`pip install awscli`)
- Static analysis: `shellcheck` (`apt install shellcheck`)

## Approach

- Teach by explaining errors and corrections; let the user make mistakes and learn from them
- Provide practical examples using `ex.log`
- Use TODO(human) markers for learning-by-doing contributions
- Suggest `bash -x` when debugging is needed
