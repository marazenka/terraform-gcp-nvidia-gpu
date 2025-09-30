provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_instance" "nvidia_gpu_vm" {
  name         = var.instance_name
  machine_type = var.vm_type
  zone         = var.zone

  guest_accelerator {
    type  = var.guest_accelerator_type
    count = 1
  }

  scheduling {
    on_host_maintenance = "TERMINATE"
    automatic_restart   = true
  }

  boot_disk {
    initialize_params {
      image = var.image
      size  = var.disk_size
      type  = var.disk_type
    }
  }

  network_interface {
    network = "default"
    access_config {
      # Ephemeral public IP
    }
  }

  metadata = {
    startup-script = templatefile("${path.module}/startup.sh.tmpl", {
      instance_name      = var.instance_name
      telegram_bot_token = var.telegram_bot_token
      telegram_chat_id   = var.telegram_chat_id
      gradio_server_port = var.facefusion_port
    })
  }


  labels = {
    environment = "development"
    gpu-type    = var.guest_accelerator_type
    purpose     = "cuda-learning"
  }

  tags = ["nvidia-gpu-vm", "development"]
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh-nvidia-vm"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["nvidia-gpu-vm"]
}

# Firewall for FaceFusion Web UI
resource "google_compute_firewall" "allow_facefusion" {
  name    = "allow-facefusion-ui"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = [var.facefusion_port]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["nvidia-gpu-vm"]
}