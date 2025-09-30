# terraform-gcp-nvidia-gpu Project

This project automates the deployment of a Google Cloud infrastructure with NVIDIA GPU support, including a virtual machine instance equipped with GPUs. The startup script (`startup.sh`) installs NVIDIA drivers, CUDA Toolkit, Miniconda, and sets up a [FaceFusion](https://docs.facefusion.io/) environment for AI-powered face manipulation tasks.

## Features
- Automated provisioning of Google Cloud VM instances with NVIDIA GPUs (e.g., T4, L4, A100) on a base Ubuntu image for cost efficiency (no pre-built NVIDIA Marketplace images used).
- Example startup script (`startup.sh`) that installs NVIDIA drivers, CUDA Toolkit 12.9, Miniconda, and sets up a [FaceFusion](https://docs.facefusion.io/) environment.
- Flexibility: Users can replace the startup script with their own to install any software, as the VM starts from a clean Ubuntu base.
- Cloning and installation of the [FaceFusion](https://docs.facefusion.io/) repository with CUDA-accelerated ONNX runtime.
- Launch of [FaceFusion](https://docs.facefusion.io/) web interface on public IP of instance at port 7860.

## Prerequisites
Before running this Terraform configuration, ensure the following are installed and configured on your local machine:

- **Terraform or OpenTofu**: Version 1.0 or later. Download Terraform from [terraform.io](https://www.terraform.io/downloads) or OpenTofu from [opentofu.org](https://opentofu.org/). This project is compatible with both.
- **Google Cloud SDK (gcloud CLI)**: Install from [cloud.google.com/sdk](https://cloud.google.com/sdk/docs/install).
  - Authenticate with your Google Cloud account: `gcloud auth login`
  - Set your project: `gcloud config set project YOUR_PROJECT_ID`
  - Enable required APIs: `gcloud services enable compute.googleapis.com`
## Setting Up GPU Quotas
To use NVIDIA GPUs in Google Cloud, you need to configure quotas and enable billing:

1. **Enable Billing**: Ensure your Google Cloud project has billing enabled. Go to the [Billing page](https://console.cloud.google.com/billing) in the GCP Console and link a payment method.

2. **Request GPU Quotas**: By default, GPU quotas are set to 0. Request an increase:
   - Go to the [Quotas page](https://console.cloud.google.com/iam-admin/quotas) in GCP Console.
   - Filter by "GPU" or "NVIDIA".
   - Select the quota for your desired GPU type (e.g., NVIDIA Tesla T4 GPUs) and region.
   - Click "Edit quotas" and submit a request for the required amount (e.g., 1 GPU).
   - Approval may take a few hours to days; monitor your email for updates.

## GPU and VM Compatibility
Not all VM machine types support all GPU types. Below is a summary of compatible combinations (based on GCP documentation):

| GPU Type          | Compatible VM Families | Minimum VM Type | Notes |
|-------------------|------------------------|-----------------|-------|
| nvidia-tesla-t4  | N1, A2, G2            | n1-standard-4  | General-purpose GPU. |
| nvidia-l4        | G2, A2                | g2-standard-8  | High-performance for AI/ML. |
| nvidia-tesla-a100| A2, G2                | a2-highgpu-1g  | High-end for deep learning. |
| nvidia-tesla-v100| N1, A2                | n1-highmem-8   | Older generation. |

Ensure your `vm_type` and `guest_accelerator_type` in `terraform.tfvars` are compatible. For example, use `g2-standard-8` with `nvidia-l4`. Check [GCP GPU documentation](https://cloud.google.com/compute/docs/gpus) for the latest details.

## Cost Considerations
Using Google Cloud resources incurs costs:
- **VM Instances**: Charged per hour for vCPUs and RAM based on machine type (e.g., g2-standard-8).
- **GPUs**: Expensive; nvidia-l4 or nvidia-tesla-a100 can cost hundreds of dollars per hour.
- **Disks**: Charged for storage and I/O operations.

Be mindful of costs - GPU instances can accumulate charges quickly. Always destroy resources when not in use:
```sh
terraform destroy
```
Monitor usage in the [GCP Billing Console](https://console.cloud.google.com/billing). Use preemptible instances or spot VMs for testing to reduce costs.

## Installation
1. Clone this repository:
   ```sh
   git clone https://github.com/marazenka/terraform-gcp-nvidia-gpu.git
   cd terraform-gcp-nvidia-gpu
   ```

2. Copy the example variables file and edit it:
   ```sh
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

## Configuration
Edit `terraform.tfvars` to customize:
- Project ID
- Region and zone
- Machine type (GPU-enabled)
- GPU type and count
- Disk size
- Disk type

## Usage
1. Initialize Terraform:
   ```sh
   terraform init
   ```

2. Validate the configuration:
   ```sh
   terraform validate
   ```

3. Plan the deployment:
   ```sh
   terraform plan
   ```

4. Apply the configuration:
   ```sh
   terraform apply
   ```

5. After deployment, access the VM via SSH using the provided output command.
   ```sh
   gcloud compute ssh <instance_name> --zone=<zone>
   ```

6. Check the FaceFusion interface at `http://<VM_EXTERNAL_IP>:7860`.

7. To suspend or stop the instance, use:
   ```sh
   gcloud compute instances stop <instance_name> --zone=<zone>
   ```

8. To start it again (take care of potential IP changes, this command will show the new external IP):
   ```sh
   gcloud compute instances start <instance_name> --zone=<zone>
   ```

9. To destroy the infrastructure:
   ```sh
   terraform destroy
   ```

10. To execute apply and destroy in non-interactive mode, use:
    ```sh
    terraform apply -auto-approve
    terraform destroy -auto-approve
    ```

## Variables
| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `project_id` | GCP Project ID | string | - |
| `region` | GCP Region | string | - |
| `zone` | GCP Zone | string | - |
| `instance_name` | VM Instance Name | string | - |
| `vm_type` | Type of VM instance (e.g., g2-standard-8) | string | - |
| `guest_accelerator_type` | Type of GPU to attach (e.g., nvidia-l4) | string | - |
| `image` | Image type for the boot disk (e.g., ubuntu-os-cloud/ubuntu-2204-lts) | string | - |
| `disk_size` | Size of the boot disk in GB | number | - |
| `disk_type` | Type of the boot disk (e.g., pd-standard) | string | - |
| `facefusion_port` | Port for FaceFusion Web UI | string | `7860` |

## Outputs
After deployment, the following outputs are available:
- `ssh_command`: SSH command to connect to the instance (e.g., `gcloud compute ssh instance-name --zone=zone`).
- `facefusion_web_access_url`: URL to access the FaceFusion web UI (e.g., `http://external-ip:7860/`).
- `log_gpu_install`: Command to view GPU installation logs on the VM (`tail -f /var/log/gpu-install.log`).
- `log_face_fusion`: Command to view FaceFusion logs on the VM (`tail -f /var/log/facefusion.log`).
- `start_instance_command`: Command to start the instance (note: IP may change).
- `stop_instance_command`: Command to stop the instance.

## Project Structure
- `main.tf`: Main Terraform configuration for VM and GPU resources.
- `variables.tf`: Input variables definitions.
- `outputs.tf`: Output values.
- `provider.tf`: Google Cloud provider configuration.
- `startup.sh`: Startup script for VM initialization.
- `.gitignore`: Git ignore rules.
- `README.md`: This file.

## Troubleshooting
- Ensure your Google Cloud project has GPU quotas allocated.
- Check VM logs: `gcloud compute instances get-serial-port-output <instance_name> --zone=<zone>`
- If NVIDIA drivers fail to install, check `/var/log/gpu-install.log` on the VM.
- If FaceFusion fails to start, check `/var/log/facefusion.log` on the VM.

## Contributing
Contributions are welcome! Please open an issue or submit a pull request.

## Telegram Notification (Optional)

This project supports sending Telegram notifications about the VM provisioning and setup process. The startup script will log key events to your Telegram chat, including:
- VM startup and beginning of driver installation
- Completion of NVIDIA driver and CUDA installation (before reboot)
- Start of FaceFusion/AI environment setup (Miniconda, CUDA libs, FaceFusion repo)
- Successful launch of FaceFusion (with web access URL)

To enable this feature:

1. **Create a Telegram Bot**
   - Talk to [@BotFather](https://t.me/BotFather) in Telegram and create a new bot. Save the token (e.g., `123456789:ABC-DEF1234ghIkl-zyx57W2v1u123ew11`).

2. **Get Your Chat ID**
   - You can use [@userinfobot](https://t.me/userinfobot) or send a message to your bot and use the Telegram API to get your chat ID.
   ```bash
   https://api.telegram.org/bot{token}/getUpdates
   ```

3. **Configure Variables**
   - In your `terraform.tfvars` (or via environment variables), set:
     ```hcl
     telegram_bot_token = "<your_bot_token>"
     telegram_chat_id  = "<your_chat_id>"
     ```

4. **How it works**
   - The startup script will send a series of log messages to your Telegram chat as the VM is provisioned and configured. Example messages:
     - `[instance_name] Startup script launched. Installing NVIDIA drivers and CUDA...`
     - `[instance_name] NVIDIA drivers and CUDA installed. Rebooting now...`
     - `[instance_name] Starting FaceFusion/AI environment setup (Miniconda, CUDA libs, FaceFusion repo)...`
     - `[instance_name] FaceFusion has been started and is accessible at http://<external-ip>:7860`

5. **Disable notification**
   - Leave `telegram_bot_token` or `telegram_chat_id` empty in your variables to skip notification.

---