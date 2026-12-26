#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE="$(cd "$SCRIPT_DIR/.." && pwd)"
MODEL_DIR="$BASE/models"

MOTOR=""
NGL=999

if [[ "${1:-}" == "cpu" ]]; then
    MOTOR="$BASE/bin/linux/cpu"
    NGL=0
elif command -v nvidia-smi >/dev/null 2>&1 && [[ -x "$BASE/bin/linux/cuda12/llama-server" ]]; then
    MOTOR="$BASE/bin/linux/cuda12"
    NGL=999
elif [[ -x "$BASE/bin/linux/vulkan/llama-server" ]]; then
    MOTOR="$BASE/bin/linux/vulkan"
    NGL=999
elif [[ -x "$BASE/bin/linux/cpu/llama-server" ]]; then
    MOTOR="$BASE/bin/linux/cpu"
    NGL=0
fi

if [[ -z "$MOTOR" || ! -x "$MOTOR/llama-server" ]]; then
    echo "[ERROR] No se encontro llama-server ejecutable en bin/linux/{cuda12,vulkan,cpu}."
    exit 1
fi

echo "Raiz: $BASE   Motor: $MOTOR   (-ngl $NGL)"
echo "[1] Qwen3-4B   [2] Gemma 4 26B (MoE)   [3] Salir"
read -rp "Opcion: " OP

[[ "$OP" == "3" ]] && exit 0

MODEL=""
if [[ "$OP" == "1" ]]; then
    MODEL="$(find "$MODEL_DIR" -iname '*qwen*.gguf' | head -n 1)"
elif [[ "$OP" == "2" ]]; then
    MODEL="$(find "$MODEL_DIR" -iname '*gemma*.gguf' | head -n 1)"
fi

if [[ -z "$MODEL" ]]; then
    echo "[ERROR] Opcion invalida o no se encontro un archivo .gguf en $MODEL_DIR"
    exit 1
fi

echo ""
echo "Cargando: $MODEL"
echo "Servidor API en: http://127.0.0.1:8080"
echo ""

export LD_LIBRARY_PATH="$MOTOR:${LD_LIBRARY_PATH:-}"
cd "$MOTOR"
./llama-server -m "$MODEL" -c 8192 -ngl "$NGL" --host 127.0.0.1 --port 8080