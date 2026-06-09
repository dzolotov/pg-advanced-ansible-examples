# 02 — Terraform → inventory для Ansible

Связка **IaC ↔ конфигурация**: Terraform создаёт ВМ, прокидывает в них
cloud-init из примера `01`, а `outputs.tf` отдаёт данные, из которых
`generate_inventory.sh` собирает готовый Ansible inventory. Так инфраструктура
и её адреса не вбиваются руками — они производны от состояния Terraform.

## Файлы

| Файл | Назначение |
|------|-----------|
| `main.tf` | сеть, подсеть, ВМ (`for_each` по `var.hosts`), подключение `user-data` |
| `variables.tf` | параметры стенда: облако, зона, размеры ВМ, список узлов |
| `outputs.tf` | output `inventory` (hostname → public_ip/private_ip/role) |
| `generate_inventory.sh` | `terraform output -json` → `inventory.ini` с группами |

## Поток работы

```bash
# 1. Инициализация (скачивает провайдер yandex)
terraform init

# 2. Проверка плана
terraform plan

# 3. Создание инфраструктуры
terraform apply

# 4. Генерация inventory из состояния Terraform
./generate_inventory.sh > inventory.ini

# 5. Проверка связи Ansible с поднятыми ВМ
ansible -i inventory.ini all -m ansible.builtin.ping
```

## Почему два output'а

- `inventory` — **структурированный** (map of objects). Из него скрипт строит
  группы `db_master` / `db_replicas` по полю `role`. Это основной мост.
- `ansible_hosts` — плоский список `host ansible_host=IP` для быстрой ручной
  проверки без jq.

## Аутентификация Yandex Cloud

Не храните токен в `.tf`. Задайте окружением:

```bash
export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=<cloud_id>
export YC_FOLDER_ID=<folder_id>
```

либо положите значения в `terraform.tfvars` (он в `.gitignore`).

## Валидация (без создания ресурсов)

```bash
terraform fmt -check    # форматирование
terraform init -backend=false
terraform validate      # корректность конфигурации
```

> `terraform validate` проверяет синтаксис и связи ресурсов **локально**, не
> обращаясь к облаку и ничего не создавая.

## Дальше

→ `03-ansible-basics` — первый inventory, `ansible.cfg` и проверка связи.
