# 01 — cloud-init: начальная инициализация ВМ

`cloud-init` — стандарт автоматической настройки облачных ВМ при **первой**
загрузке. Это «нулевой» шаг автоматизации: пока на машине нет пользователя с
SSH-ключом и установленного Python, Ansible подключиться не может. cloud-init
готовит этот плацдарм.

## Что делает `user-data`

| Шаг | Зачем |
|-----|-------|
| Создаёт пользователя `ansible` с sudo без пароля | под ним будет работать Ansible |
| Кладёт SSH-ключ в `authorized_keys` | вход только по ключу, без пароля |
| Ставит `python3`, `python3-apt` | обязательное требование Ansible на управляемом хосте |
| Задаёт hostname и таймзону | предсказуемое окружение |
| Отключает вход по паролю и под root | базовая безопасность |

## Как использовать

### Yandex Cloud (CLI)

```bash
yc compute instance create \
  --name db1 \
  --zone ru-central1-a \
  --network-interface subnet-name=default,nat-ip-version=ipv4 \
  --create-boot-disk image-family=ubuntu-2404-lts,size=20 \
  --metadata-from-file user-data=user-data
```

### Любой провайдер с поддержкой cloud-init

Содержимое файла `user-data` передаётся в поле **user-data** (метаданные ВМ).
В примере `02-terraform-inventory` тот же файл подключается через Terraform
(`metadata.user-data`), что полностью убирает ручные шаги.

### Проверка после загрузки

```bash
# Маркер успешной инициализации
ssh ansible@<IP> 'cat /var/log/cloud-init-done.marker'
# Полный лог cloud-init
ssh ansible@<IP> 'sudo cat /var/log/cloud-init-output.log'
# Статус
ssh ansible@<IP> 'cloud-init status --long'
```

## ⚠️ Перед запуском

Замените placeholder-ключ `ssh-ed25519 AAAA...REPLACEME` на содержимое своего
публичного ключа:

```bash
cat ~/.ssh/id_ed25519.pub
```

## Валидация синтаксиса

`user-data` — это YAML с заголовком `#cloud-config`. Проверить структуру:

```bash
# Строгая проверка облачным валидатором (если установлен cloud-init):
cloud-init schema --config-file user-data
# Либо просто как YAML:
python3 -c "import yaml,sys; yaml.safe_load(open('user-data'))" && echo OK
```

## Дальше

→ `02-terraform-inventory` — поднимаем ВМ с этим `user-data` через Terraform и
сразу получаем inventory для Ansible.
