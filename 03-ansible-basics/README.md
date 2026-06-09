# 03 — Основы Ansible: inventory, ansible.cfg, первый playbook

Три кита, без которых не работает ни один проект Ansible: **inventory** (кем
управляем), **ansible.cfg** (как подключаемся) и **playbook** (что делаем).

## Файлы

| Файл | Назначение |
|------|-----------|
| `inventory.ini` | список хостов в формате INI (группы master/replicas) |
| `inventory.yml` | тот же inventory в YAML — нагляднее для вложенности |
| `ansible.cfg` | настройки подключения, повышения прав, ускорения SSH |
| `01_ping.yml` | первый playbook: `ping` + сбор фактов `setup` |

## Inventory: INI или YAML?

Оба описывают одни и те же хосты и группы. INI компактнее для статичных
стендов; YAML удобнее для сложных структур и переменных. Выбирайте любой —
в `ansible.cfg` указан `inventory.ini`.

```
postgresql
├── db_master   → db1
└── db_replicas → db2, db3
```

## Запуск

```bash
# Быстрая проверка связи (ad-hoc, без playbook)
ansible all -m ansible.builtin.ping

# Через playbook — ping + факты
ansible-playbook 01_ping.yml

# Только мастер
ansible-playbook 01_ping.yml --limit db_master

# С YAML-inventory вместо дефолтного
ansible-playbook -i inventory.yml 01_ping.yml
```

## Что такое «факты» (facts)

`ansible.builtin.setup` собирает с хоста сотни переменных: ОС, CPU, RAM, диски,
сеть. Их потом используют для **вычисляемой** конфигурации — например, в
примере `05` `shared_buffers` считается от `ansible_memtotal_mb`.

## Валидация

```bash
# Проверка синтаксиса playbook (без подключения к хостам)
ansible-playbook --syntax-check 01_ping.yml

# Линтер YAML
yamllint 01_ping.yml inventory.yml
```

## Дальше

→ `04-postgresql-install` — ставим PostgreSQL 18 из официального репозитория.
