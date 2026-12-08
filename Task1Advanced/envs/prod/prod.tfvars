vm_name       = "future20-prod-vm"
zone          = "ru-central1-a"
cores         = 4
memory        = 8
core_fraction = 100
disk_size     = 80
disk_type     = "network-ssd"
image_family  = "ubuntu-2204-lts"
nat           = true
ssh_user      = "ubuntu"

# Замените на реальные значения перед apply
subnet_id      = "e9bxxxxxxxxxxxxxxxxxxxxxxx"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIREPLACE_WITH_YOUR_PUBLIC_KEY user@host"

labels = {
  env     = "prod"
  project = "future-2-0"
  managed = "terraform"
}
