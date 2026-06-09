# 05 — Управление конфигурацией PostgreSQL

Два разных подхода к управлению конфигами на одном плейбуке:

| Цель | Модуль | Когда применять |
|------|--------|-----------------|
| `conf.d/10-custom.conf` | `ansible.builtin.template` | наш drop-in поверх дефолтов |
| `pg_hba.conf` | `blockinfile` + `lineinfile` | правим **часть** файла, не затирая остальное |

Идея: параметры PostgreSQL отдаём отдельным файлом-шаблоном в `conf.d`.
`pg_hba.conf` часто содержит правила от пакета/других ролей — поэтому
добавляем только **управляемый блок** (`blockinfile`) и точечно переключаем
отдельную строку (`lineinfile`), не переписывая весь файл.

> **Почему не перезаписываем `postgresql.conf` целиком.** На Debian/Ubuntu
> основной `postgresql.conf` создан `pg_createcluster` и содержит критичные
> директивы путей (`data_directory`, `hba_file`, `ident_file`). Если затереть
> его шаблоном, служба `postgresql@18-main` не стартует. Поэтому наши параметры
> кладутся в `conf.d/10-custom.conf` — Debian уже подключает этот каталог
> строкой `include_dir = 'conf.d'`, и значения **переопределяют** дефолтные
> (последний `include` выигрывает).

## Файлы

```
05-postgresql-config/
├── configure_postgresql.yml      # плейбук
├── templates/postgresql.conf.j2  # шаблон конфига
├── inventory.ini
└── ansible.cfg
```

## Ключевые приёмы

- **Вычисляемая память.** `shared_buffers`, `work_mem` и др. считаются от
  `ansible_memtotal_mb` — поэтому `gather_facts: true` обязателен.
- **Профили окружения.** Переменная `pg_environment`
  (`development`/`staging`/`production`) меняет уровень логирования прямо в
  шаблоне через `{% if %}`.
- **Handler `reload`.** Изменения конфигурации применяются через
  `ansible.builtin.systemd_service: state=reloaded` — без рестарта сервера и
  разрыва соединений (большинство параметров этого достаточно).
- **`backup: true`.** Перед каждым изменением Ansible сохраняет копию старого
  файла.

## Запуск

```bash
# С показом изменений (рекомендуется)
ansible-playbook -i inventory.ini configure_postgresql.yml --diff

# Dry-run: что изменится, но не применять
ansible-playbook -i inventory.ini configure_postgresql.yml --check --diff

# Другое окружение
ansible-playbook -i inventory.ini configure_postgresql.yml -e pg_environment=production
```

## reload или restart?

- `reload` — перечитать конфиг без остановки (для `pg_hba.conf`, большинства
  параметров `postgresql.conf`).
- `restart` — нужен для параметров, помеченных в документации как требующие
  перезапуска (например, `shared_buffers`, `shared_preload_libraries`).

В учебном примере используется `reload`; в реальном проекте разделите параметры
на «reload-safe» и «restart-required» и навесьте два разных handler'а.

## Валидация

```bash
ansible-playbook --syntax-check configure_postgresql.yml
yamllint configure_postgresql.yml
```

## Дальше

→ `06-dba-operations` — повседневные операции DBA через `community.postgresql`.
