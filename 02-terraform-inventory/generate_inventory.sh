#!/usr/bin/env bash
# generate_inventory.sh — мост IaC → конфигурация.
#
# Берёт output `inventory` из Terraform (`terraform output -json`) и собирает
# готовый Ansible inventory в формате INI с группами master/replicas.
#
# Использование:
#   ./generate_inventory.sh > inventory.ini
#   ansible-playbook -i inventory.ini ../03-ansible-basics/01_ping.yml
#
# Требует: terraform, jq.

set -euo pipefail

# Каталог скрипта — чтобы terraform читал нужный state независимо от CWD.
cd "$(dirname "$0")"

command -v jq >/dev/null || { echo "Нужен jq (brew install jq)" >&2; exit 1; }

# Достаём структурированный output. -raw нельзя (это объект), берём json.
DATA="$(terraform output -json inventory)"

# Шапка inventory
cat <<'HEADER'
# Inventory сгенерирован из Terraform output (generate_inventory.sh)
# НЕ редактируйте вручную — перезапустите скрипт после terraform apply.
HEADER
echo

# Все хосты с публичными IP
echo "[postgresql]"
echo "$DATA" | jq -r 'to_entries[] | "\(.key) ansible_host=\(.value.public_ip)"'
echo

# Группа master
echo "[db_master]"
echo "$DATA" | jq -r 'to_entries[] | select(.value.role=="master") | .key'
echo

# Группа replicas
echo "[db_replicas]"
echo "$DATA" | jq -r 'to_entries[] | select(.value.role=="replica") | .key'
echo

# Вложенная группа и общие переменные подключения
cat <<'FOOTER'
[postgresql:children]
db_master
db_replicas

[postgresql:vars]
ansible_user=ansible
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args=-o StrictHostKeyChecking=no
FOOTER
