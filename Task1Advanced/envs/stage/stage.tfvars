vm_name       = "future20-stage-vm"
zone          = "ru-central1-a"
cores         = 2
memory        = 4
core_fraction = 50
disk_size     = 40
disk_type     = "network-ssd"
image_family  = "ubuntu-2204-lts"
nat           = true
ssh_user      = "ubuntu"

# Замените на реальные значения перед apply
subnet_id      = "e9bxxxxxxxxxxxxxxxxxxxxxxx"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIREPLACE_WITH_YOUR_PUBLIC_KEY user@host"

labels = {
  env     = "stage"
  project = "future-2-0"
  managed = "terraform"
}
