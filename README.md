# IA Portatil (Windows & Linux)

Entorno local y portatil para ejecutar modelos **LLM en formato `.gguf`** desde un disco externo o USB en **Windows y Linux**, compartiendo los mismos modelos y sin depender de la letra de unidad (`D:`, `E:`, `F:`) ni de tener GPU NVIDIA.

![Windows](https://img.shields.io/badge/OS-Windows-0078D6?logo=windows&logoColor=white)
![Linux](https://img.shields.io/badge/OS-Linux-FCC624?logo=linux&logoColor=black)
![API](https://img.shields.io/badge/API-OpenAI%20Compatible-412991)
![Portatil](https://img.shields.io/badge/Motores-CUDA%20%7C%20Vulkan%20%7C%20CPU-2EA44F)

## Caracteristicas
- **Multiplataforma:** comparte `models/` entre Windows y Linux (Ubuntu).
- **Comando global `ia`:** estado, arranque, parada y consultas en PowerShell (`configs/powershell-profile.ps1`) y Bash (`configs/bashrc-ia.sh`).
- **Deteccion automatica:** elige `cuda12` (NVIDIA) -> `vulkan` (Intel/AMD) -> `cpu` (`-ngl 0`).
- **Modo sin rastro (PC prestada):** ejecutalo desde `scripts/` sin tocar `$PROFILE`, `~/.bashrc`, `.gitconfig` ni VS Code.
- **API local:** levanta `llama-server` en `http://127.0.0.1:8080/v1`.
- **VS Code:** plantilla para **Continue** en `configs/continue-config.yaml`.

## Estructura
- `scripts/`: `IA-Portatil.bat`, `Preguntar.ps1`, `ia.cmd` (Windows) y `ia-portatil.sh`, `preguntar.sh` (Linux).
- `configs/`: `powershell-profile.ps1`, `bashrc-ia.sh`, `continue-config.yaml`.
- `bin/` (ignorado por Git): `cuda12/`, `vulkan/`, `cpu/` (Windows) y `linux/{cuda12,vulkan,cpu}/` (Linux).
- `models/` (ignorado por Git): archivos `.gguf` compartidos.

## Compatibilidad de motores
| Equipo | Motor | Windows | Linux |
| :--- | :--- | :--- | :--- |
| NVIDIA | `cuda12` (`-ngl 999`) | `ia start` / `scripts\IA-Portatil.bat` | `ia start` / `bash scripts/ia-portatil.sh` |
| Intel / AMD | `vulkan` (`-ngl 999`) | `ia start` / `scripts\IA-Portatil.bat` | `ia start` / `bash scripts/ia-portatil.sh` |
| CPU | `cpu` (`-ngl 0`) | `ia start cpu` / `scripts\IA-Portatil.bat cpu` | `ia start cpu` / `bash scripts/ia-portatil.sh cpu` |

## Inicio rapido (Windows)
1. Copia los motores `cuda12`, `vulkan` y `cpu` en `bin\`.
2. **Importante (CUDA 12):** copia tambien las DLL de `vendor\win-llama-cuda12-vendor-v2` de LM Studio (`cudart64_12.dll`, `cublas64_12.dll`, `cublasLt64_12.dll`) en `bin\cuda12\`.
3. Coloca tus `.gguf` en `models\`.
4. Opcional: instala `configs\powershell-profile.ps1` en `$PROFILE` y usa `ia start`.

## Inicio rapido (Linux / Ubuntu)
1. Coloca los binarios de Linux en `bin/linux/{cuda12,vulkan,cpu}/`.
2. Instala dependencias y permisos: `sudo apt install -y curl jq && chmod +x bin/linux/*/llama-server scripts/*.sh`
3. Opcional: `cat configs/bashrc-ia.sh >> ~/.bashrc && source ~/.bashrc`
4. Usa `ia start` o `bash scripts/ia-portatil.sh` y pregunta con `bash scripts/preguntar.sh "Hola"`.

## VS Code (Continue)
Copia `configs/continue-config.yaml` a `~/.continue/config.yaml` (Windows: `%USERPROFILE%\.continue\config.yaml`) y usa `Ctrl + L` seleccionando **IA Local (127.0.0.1:8080)**.

> Los modelos `.gguf` y los binarios (`.exe`, `.dll`, `.so`) estan excluidos en `.gitignore`.