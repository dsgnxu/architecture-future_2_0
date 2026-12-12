data "yandex_compute_image" "os" {
  family = var.image_family
}

resource "yandex_compute_disk" "boot" {
  name     = "${var.name}-boot"
  type     = var.disk_type
  zone     = var.zone
  image_id = data.yandex_compute_image.os.id
  size     = var.disk_size
  labels   = var.labels
}

resource "yandex_compute_instance" "this" {
  name        = var.name
  zone        = var.zone
  platform_id = var.platform_id
  labels      = var.labels

  resources {
    cores         = var.cores
    memory        = var.memory
    core_fraction = var.core_fraction
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot.id
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = var.nat
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }

  allow_stopping_for_update = true
}
