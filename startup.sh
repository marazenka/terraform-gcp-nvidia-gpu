#!/bin/bash
set -e

# Logging the installation process
exec > >(tee -a /var/log/gpu-install.log)
exec 2>&1

# Function to start FaceFusion
start_facefusion() {
    echo "Starting FaceFusion..."
    # Activate conda and run FaceFusion
    source $HOME/miniconda3/etc/profile.d/conda.sh
    conda activate facefusion
    export GRADIO_SERVER_NAME=0.0.0.0
    export GRADIO_SERVER_PORT=7860
    cd $HOME/facefusion
    nohup python facefusion.py run --open-browser > /var/log/facefusion.log 2>&1 &
}

# Check if nvidia-smi is installed
if command -v nvidia-smi &> /dev/null; then
    # Check if Miniconda is installed (indicates post-reboot setup)
    if [ -d "$HOME/miniconda3" ]; then
        echo "Miniconda is installed."
        start_facefusion
        exit 0
    else
        echo "Nvidia drivers are installed, but Miniconda is missing. Installing FF..."
        apt-get update
        apt-get -y install git-all ffmpeg curl

        # Install Miniconda
        curl -LO https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh

        # run the installer non-interactively (-b) and specify the installation path (-p)
        bash Miniconda3-latest-Linux-x86_64.sh -b -p $HOME/miniconda3

        # Initialize conda
        source $HOME/miniconda3/etc/profile.d/conda.sh

        # Initialize conda for bash shell
        $HOME/miniconda3/bin/conda init bash

        # set conda to auto-accept licenses during create the environment
        export CONDA_PLUGINS_AUTO_ACCEPT_TOS=yes
        conda create --name facefusion python=3.12 pip=25.0 -y
        conda activate facefusion

        # versions are aligned with the official FaceFusion repo requirements
        conda install nvidia/label/cuda-12.9.1::cuda-runtime nvidia/label/cudnn-9.10.0::cudnn -y
        git clone https://github.com/facefusion/facefusion
        cd facefusion

        # facefusion will work with CUDA
        python install.py --onnxruntime cuda

        # reactivate the environment to ensure all changes take effect
        conda deactivate
        conda activate facefusion

        start_facefusion
        exit 0
    fi
fi

################################
# Installing NVIDIA drivers
################################

# Executing only once to install NVIDIA drivers and CUDA
echo "Installing NVIDIA drivers..."

# Update system and install dependencies
apt-get update
apt-get install -y wget gnupg gcc build-essential curl

# Installation of NVIDIA drivers
apt-get install -y nvidia-headless-575-server nvidia-utils-575-server

# Adding CUDA repository and key
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2204/x86_64/cuda-keyring_1.1-1_all.deb
dpkg -i cuda-keyring_1.1-1_all.deb
apt-get update

# Installation of CUDA Toolkit
apt-get install -y cuda-toolkit-12-9

echo "NVIDIA drivers and CUDA installation completed"
echo "Please reboot the system before running FaceFusion"

# Delayed reboot
nohup bash -c 'sleep 10; reboot' &