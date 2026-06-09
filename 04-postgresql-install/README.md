# 04 — Установка PostgreSQL 18

Установка PostgreSQL 18 из официального репозитория **PGDG**
(apt.postgresql.org). В Ubuntu по умолчанию лежит более старая версия, поэтому
подключаем официальный репозиторий — так получаем именно PostgreSQL 18 и
свежие минорные обновления.

## Файлы

| Файл | Назначение |
|------|-----------|
| `install_postgresql.yml` | плейбук установки: ключ → репозиторий → пакеты → служба |
| `inventory.ini` | список хостов |
| `ansible.cfg` | настройки подключения |

## Что делает плейбук

1. Ставит предпосылки (`gnupg`, `ca-certificates`, `acl`).
2. Скачивает GPG-ключ PGDG в `/etc/apt/keyrings/pgdg.asc`
   (современный способ; устаревший `apt_key` **не** используется).
3. Подключает репозиторий через `deb [signed-by=...]`.
4. Ставит `postgresql-18`, `-contrib`, `-client` и `python3-psycopg2`.
5. Запускает службу через `ansible.builtin.systemd_service` и ставит в автозагрузку.
6. Печатает версию сервера и статус кластера (`pg_lsclusters`).

> При установке пакета `postgresql-18` Debian/Ubuntu **автоматически**
> инициализирует кластер `main` (через `pg_createcluster`), поэтому отдельный
> шаг `initdb` не нужен.

## Запуск

```bash
ansible-playbook -i inventory.ini install_postgresql.yml

# Dry-run без изменений
ansible-playbook -i inventory.ini install_postgresql.yml --check
```

## Почему `python3-psycopg2`

Модули коллекции `community.postgresql` (примеры `05`, `06`) работают через
Python-драйвер `psycopg2`. Без него `postgresql_db`, `postgresql_user` и др.
выполняться не будут.

## Валидация

```bash
ansible-playbook --syntax-check install_postgresql.yml
yamllint install_postgresql.yml
```

## Дальше

→ `05-postgresql-config` — управляем `postgresql.conf` и `pg_hba.conf`.
