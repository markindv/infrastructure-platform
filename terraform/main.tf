resource "yandex_vpc_network" "network" {
  name = "terraform-network"
}
resource "yandex_vpc_subnet" "subnet" {
  name           = "terraform-subnet"
  network_id     = yandex_vpc_network.network.id
  zone           = "ru-central1-a"
  v4_cidr_blocks = ["192.168.10.0/24"]
}
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts-oslogin"
}
resource "yandex_compute_instance" "vm" {
  name                      = "terraform-vm"
  zone                      = "ru-central1-a"
  allow_stopping_for_update = true
  resources {
    cores  = 2
    memory = 4
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
    }
  }
  network_interface {
    subnet_id = yandex_vpc_subnet.subnet.id
    nat       = true
  }
  metadata = {
    ssh-keys = "dmitry:${file("~/.ssh/id_ed25519.pub")}"
  }
}
