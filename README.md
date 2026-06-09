# Ansible для PostgreSQL — практические примеры

Учебные примеры к лекции **«Ansible»** курса «Администрирование PostgreSQL.
Экспертный уровень». Каждый подкаталог самодостаточен: README + рабочие,
синтаксически валидные файлы. Примеры выстроены в сквозной сценарий — от пустой
облачной ВМ до настроенного PostgreSQL с пользователями, расширениями и бэкапом.

## Версии

| Компонент | Версия |
|-----------|--------|
| PostgreSQL | **18** |
| ansible-core | 2.21 (целевая; примеры проверены под 2.20.5) |
| community.postgresql | 4.2.0 |
| ansible.posix | 2.1.0 |
| Terraform | ≥ 1.5 |
| ОС управляемых хостов | Ubuntu 24.04 LTS |

Везде используются полные имена модулей (**FQCN**): `ansible.builtin.*`,
`community.postgresql.*`. Аутентификация PostgreSQL — `scram-sha-256`.

## Порядок прохождения

| # | Каталог | Тема | Ключевые инструменты |
|---|---------|------|----------------------|
| 01 | [`01-cloud-init`](01-cloud-init/) | Инициализация ВМ при первой загрузке | cloud-init `user-data` |
| 02 | [`02-terraform-inventory`](02-terraform-inventory/) | IaC → inventory для Ansible | Terraform, `terraform output -json` |
| 03 | [`03-ansible-basics`](03-ansible-basics/) | inventory, `ansible.cfg`, первый playbook | `ping`, `setup` (facts) |
| 04 | [`04-postgresql-install`](04-postgresql-install/) | Установка PostgreSQL 18 из PGDG | `apt`, `get_url`, `apt_repository`, `systemd_service` |
| 05 | [`05-postgresql-config`](05-postgresql-config/) | Управление `postgresql.conf` / `pg_hba.conf` | `template`, `blockinfile`, `lineinfile`, handlers |
| 06 | [`06-dba-operations`](06-dba-operations/) | Базы, роли, привилегии, расширения, бэкап | `community.postgresql.*`, `cron` |

### Логика сценария

```
01 cloud-init ─→ готовит пользователя+SSH+python на ВМ
02 terraform  ─→ поднимает ВМ (с cloud-init) и отдаёт inventory
03 basics     ─→ проверяем связь Ansible ↔ хосты
04 install    ─→ ставим PostgreSQL 18
05 config     ─→ настраиваем конфиги
06 dba        ─→ создаём БД/пользователей/расширения + бэкап
```

## Предварительные требования

```bash
# Ansible + коллекции
ansible-galaxy collection install community.postgresql ansible.posix

# Terraform (для примера 02) и jq (для генерации inventory)
# Yandex Cloud CLI (yc) — если разворачиваете в Yandex Cloud
```

## Проверка примеров (без применения к серверам)

```bash
# Синтаксис всех playbook
for pb in */*.yml; do ansible-playbook --syntax-check "$pb"; done

# Линтер YAML
yamllint .

# Terraform
cd 02-terraform-inventory && terraform fmt -check && \
  terraform init -backend=false && terraform validate
```

> Все примеры предназначены **только** для проверки синтаксиса/валидации и
> запуска на тестовом стенде. Ничего не применяйте к реальным БД без ревью.

## Источник-основа

Подход, стиль и версии согласованы с базовым репозиторием курса:
<https://gitlab.com/otusdemo/postgres-advanced/ansible>
