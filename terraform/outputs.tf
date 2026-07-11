output "external_ip" {
  value = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}
output "ssh_command" {
  description = "Команда для подключения по SSH"

  value = "ssh dmitry@${yandex_compute_instance.vm.network_interface[0].nat_ip_address}"
}
