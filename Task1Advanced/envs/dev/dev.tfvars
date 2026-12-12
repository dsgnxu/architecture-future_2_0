vm_name       = "future20-dev-vm"
zone          = "ru-central1-a"
cores         = 2
memory        = 2
core_fraction = 20
disk_size     = 20
disk_type     = "network-hdd"
image_family  = "ubuntu-2204-lts"
nat           = true
ssh_user      = "ubuntu"

subnet_id      = "e9bb9ul0sffd4ilfkn49"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEU5IyHPEMA6X/iu/LN+/j54ElEV5BsNekzu6hfuLbb0 dsgnxu@gmail.com"

labels = {
  env     = "dev"
  project = "future-2-0"
  managed = "terraform"
}
