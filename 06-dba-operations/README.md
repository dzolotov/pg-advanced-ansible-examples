# 06 — Операции DBA через community.postgresql

Повседневные задачи администратора БД, автоматизированные через коллекцию
**community.postgresql** (версия 4.2.0): базы, пользователи, привилегии,
расширения — плюс резервное копирование по расписанию.

## Файлы

```
06-dba-operations/
├── dba_operations.yml          # плейбук
├── templates/pg_backup.sh.j2   # скрипт бэкапа (ставится в cron)
├── inventory.ini
└── ansible.cfg
```

## Используемые модули

| Модуль | Что делает |
|--------|-----------|
| `community.postgresql.postgresql_user` | роли/пользователи с атрибутами |
| `community.postgresql.postgresql_db` | базы данных |
| `community.postgresql.postgresql_ext` | расширения (`pg_stat_statements`, `pgcrypto`, `uuid-ossp`) |
| `community.postgresql.postgresql_privs` | привилегии (schema/database/table) |
| `community.postgresql.postgresql_query` | произвольные SQL-запросы для проверки |
| `ansible.builtin.cron` | расписание ежедневного бэкапа |

## Модель доступа в примере

- `app_user` — владелец БД `app_production`, полные права на схему `public`.
- `readonly_user` — только `CONNECT` к БД и `SELECT` на таблицы `public`.

## Бэкап

Плейбук кладёт `pg_backup.sh` в `/usr/local/bin` и регистрирует cron-задачу
(ежедневно в 03:30 от пользователя `postgres`). Скрипт делает сжатый `pg_dump`
каждой пользовательской БД и удаляет копии старше `backup_keep_days` дней.

## ⚠️ Пароли и Ansible Vault

В учебном плейбуке пароли заданы текстом и помечены `no_log: true`. **В реальном
проекте** так делать нельзя — храните их в зашифрованном vault:

```bash
ansible-vault create vault.yml
# vault.yml:
#   vault_app_password: "..."
#   vault_ro_password: "..."

ansible-playbook -i inventory.ini dba_operations.yml \
  -e @vault.yml --ask-vault-pass
```

а в playbook ссылайтесь на `password: "{{ vault_app_password }}"`.

## Запуск

```bash
ansible-playbook -i inventory.ini dba_operations.yml
ansible-playbook -i inventory.ini dba_operations.yml --limit db_master
```

## Валидация

```bash
ansible-playbook --syntax-check dba_operations.yml
yamllint dba_operations.yml
```

## Дальше

Это последний пример. Полный сценарий: `01 → 06` — от пустой ВМ до
настроенного PostgreSQL с пользователями, расширениями и бэкапом.
