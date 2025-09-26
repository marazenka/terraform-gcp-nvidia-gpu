output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "gcloud compute ssh ${google_compute_instance.nvidia_gpu_vm.name} --zone=${var.zone}"
}

output "stop_instance_command" {
  description = "Command to stop the instance"
  value       = "gcloud compute instances stop ${google_compute_instance.nvidia_gpu_vm.name} --zone=${var.zone}"
}

output "start_instance_command" {
  description = "Command to start the instance (note: IP may change)"
  value       = "gcloud compute instances start ${google_compute_instance.nvidia_gpu_vm.name} --zone=${var.zone}"
}

output "facefusion_web_access_url" {
  description = "Web UI IP of FaceFusion"
  value       = "http://${google_compute_instance.nvidia_gpu_vm.network_interface[0].access_config[0].nat_ip}:${var.facefusion_port}/"
}

output "log_gpu_install" {
  description = "to observe startup logs, use:"
  value       = "tail -f /var/log/gpu-install.log"
}

output "log_face_fusion" {
  description = "to observe facefusion logs, use:"
  value       = "tail -f /var/log/facefusion.log"
}