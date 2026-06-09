# Входные переменные стенда

variable "cloud_id" {
  description = "Yandex Cloud cloud_id"
  type        = string
  default     = "" # задайте в terraform.tfvars или через YC_CLOUD_ID
}

variable "folder_id" {
  description = "Yandex Cloud folder_id"
  type        = string
  default     = ""
}

variable "zone" {
  description = "Зона размещения ВМ"
  type        = string
  default     = "ru-central1-a"
}

variable "vm_cores" {
  description = "Количество vCPU на ВМ"
  type        = number
  default     = 2
}

variable "vm_memory_gb" {
  description = "Объём RAM в ГБ"
  type        = number
  default     = 4
}

variable "vm_disk_gb" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
  default     = 20
}

# Описание узлов кластера. Ключ карты = hostname, role попадает в группы Ansible.
variable "hosts" {
  description = "Узлы PostgreSQL-кластера (hostname => атрибуты)"
  type = map(object({
    role = string # master | replica
  }))
  default = {
    db1 = { role = "master" }
    db2 = { role = "replica" }
    db3 = { role = "replica" }
  }
}
