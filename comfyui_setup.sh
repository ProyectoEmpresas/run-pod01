#!/usr/bin/env bash
set -euo pipefail

echo "
========================================
🚀 Starting ComfyUI setup (with perms)...
========================================
"

# Crear directorios
mkdir -p /workspace/ComfyUI
mkdir -p /workspace/miniconda3

# Instalar Miniconda
if [ ! -x "/workspace/miniconda3/bin/conda" ]; then
    echo "📥 Installing Miniconda..."
    cd /workspace/miniconda3
    wget -q https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
    chmod +x Miniconda3-latest-Linux-x86_64.sh
    ./Miniconda3-latest-Linux-x86_64.sh -b -p /workspace/miniconda3 -f
else
    echo "✅ Miniconda already installed."
fi

# Inicializar conda
echo "🐍 Initializing conda..."
source /workspace/miniconda3/etc/profile.d/conda.sh || eval "$(/workspace/miniconda3/bin/conda shell.bash hook)"

# Aceptar TOS de Anaconda (evita CondaToSNonInteractiveError)
conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main || true
conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r || true

# Clonar repositorios
if [ ! -d "/workspace/ComfyUI/.git" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git /workspace/ComfyUI
fi
if [ ! -d "/workspace/ComfyUI/custom_nodes/ComfyUI-Manager/.git" ]; then
    git clone https://github.com/ltdrdata/ComfyUI-Manager.git /workspace/ComfyUI/custom_nodes/ComfyUI-Manager
fi
if [ ! -d "/workspace/ComfyUI/custom_nodes/ComfyUI_RyanOnTheInside/.git" ]; then
    git clone https://github.com/ryanontheinside/ComfyUI_RyanOnTheInside.git /workspace/ComfyUI/custom_nodes/ComfyUI_RyanOnTheInside
fi

# Crear entorno conda
if ! conda info --envs | awk '{print $1}' | grep -qx "comfyui"; then
    echo "🌟 Creating conda env comfyui..."
    conda create -n comfyui python=3.10 -y
fi

# Activar entorno
echo "🔄 Activating conda env..."
conda activate comfyui || { echo "❌ Failed to activate comfyui"; exit 1; }

# Instalar dependencias
cd /workspace/ComfyUI
pip install --upgrade pip
pip install -r requirements.txt

# PyTorch (ajusta cu121 → cu118 si tu imagen es CUDA 11.8)
/workspace/miniconda3/envs/comfyui/bin/pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121

cd /workspace/ComfyUI/custom_nodes/ComfyUI-Manager
[ -f requirements.txt ] && pip install -r requirements.txt || true

if [ -f "/workspace/ComfyUI/custom_nodes/ComfyUI_RyanOnTheInside/requirements.txt" ]; then
    cd /workspace/ComfyUI/custom_nodes/ComfyUI_RyanOnTheInside
    pip install -r requirements.txt
fi

# Desactivar entorno
conda deactivate || true

echo "
========================================
✨ Setup complete! Run:
source /workspace/miniconda3/etc/profile.d/conda.sh
conda activate comfyui
cd /workspace/ComfyUI
python main.py --listen --port 8188
========================================
"

