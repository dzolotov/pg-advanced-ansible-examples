# 02 — Terraform: поднимаем ВМ и готовим inventory для Ansible
#
# Это «мост» между IaC (Terraform создаёт инфраструктуру) и конфигурацией
# (Ansible её настраивает). Terraform поднимает ВМ, прокидывает в них cloud-init
# из примера 01, а через outputs.tf отдаёт данные, из которых скрипт
# generate_inventory.sh собирает готовый inventory.
#
# Провайдер: Yandex Cloud (стандарт для российских курсов). Подход одинаков для
# AWS/GCP — меняются только ресурсы провайдера.

terraform {
  required_version = ">= 1.5"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.120"
    }
  }
}

provider "yandex" {
  # Аутентификация задаётся переменными окружения или terraform.tfvars:
  #   YC_TOKEN / YC_CLOUD_ID / YC_FOLDER_ID  либо var.* ниже.
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

# Готовый образ Ubuntu 24.04 LTS из публичного каталога Yandex Cloud
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

# Сеть и подсеть для наших ВМ
resource "yandex_vpc_network" "pg" {
  name = "pg-network"
}

resource "yandex_vpc_subnet" "pg" {
  name           = "pg-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.pg.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

# Кластер ВМ под PostgreSQL: один master + реплики.
# for_each по карте var.hosts — добавить ноду = добавить строку в переменную.
resource "yandex_compute_instance" "pg" {
  for_each = var.hosts

  name        = each.key
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores         = var.vm_cores
    memory        = var.vm_memory_gb
    core_fraction = 50 # достаточно для учебного стенда
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.vm_disk_gb
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.pg.id
    nat       = true # выдать публичный IP
  }

  # cloud-init из примера 01 — та самая начальная инициализация ВМ
  metadata = {
    user-data = file("${path.module}/../01-cloud-init/user-data")
  }

  labels = {
    role = each.value.role
  }
}
