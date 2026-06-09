# Выходные данные — основа для Ansible inventory.
#
# Главный output `inventory` — структурированная карта:
#   hostname => { public_ip, private_ip, role }
# Скрипт generate_inventory.sh читает её через `terraform output -json`
# и превращает в ini-inventory с группами master/replicas.

output "inventory" {
  description = "Данные хостов для генерации Ansible inventory"
  value = {
    for name, vm in yandex_compute_instance.pg : name => {
      public_ip  = vm.network_interface[0].nat_ip_address
      private_ip = vm.network_interface[0].ip_address
      role       = var.hosts[name].role
    }
  }
}

# Удобный плоский список «hostname ansible_host=IP» для быстрой проверки.
output "ansible_hosts" {
  description = "Плоский список host=ip"
  value = [
    for name, vm in yandex_compute_instance.pg :
    "${name} ansible_host=${vm.network_interface[0].nat_ip_address}"
  ]
}
