# IA Portátil (Windows & Linux)

Entorno local y portátil para ejecutar modelos **LLM en formato `.gguf`** desde un disco externo o memoria USB en **Windows y Linux**, compartiendo los mismos modelos y sin depender de la letra de unidad (`D:`, `E:`, `F:`), sin requerir conexión a internet y sin necesidad obligatoria de tener GPU NVIDIA.

![Windows](https://img.shields.io/badge/OS-Windows%2010%20%7C%2011-0078D6?logo=windows&logoColor=white)
![Linux](https://img.shields.io/badge/OS-Linux%20(Ubuntu)-FCC624?logo=linux&logoColor=black)
![API](https://img.shields.io/badge/API-OpenAI%20Compatible-412991)
![Motores](https://img.shields.io/badge/Motores-CUDA%2012%20%7C%20Vulkan%20%7C%20CPU-2EA44F)
![Sin%20Rastro](https://img.shields.io/badge/Modo-Sin%20Rastro%20(PC%20Prestada)-informational)
![Offline](https://img.shields.io/badge/Privacidad-100%25%20Offline-success)
![License: MIT](https://img.shields.io/badge/Licencia-MIT-blue.svg)
![GitHub repo](https://img.shields.io/badge/GitHub-JKeen2202%2Fia--portatil-181717?logo=github)

---

## Tabla de contenidos

1. [Características](#-características)
2. [Requisitos mínimos y recomendados](#-requisitos-mínimos-y-recomendados)
3. [Estructura del proyecto](#-estructura-del-proyecto)
4. [Compatibilidad de motores](#-compatibilidad-de-motores)
5. [Guía paso a paso: descargar, extraer y ejecutar](#-guía-paso-a-paso-descargar-extraer-y-ejecutar)
   - [En Windows (10 / 11)](#-en-windows-10--11)
   - [En Linux / Ubuntu](#-en-linux--ubuntu)
6. [Referencia de comandos (`ia`)](#-referencia-de-comandos-ia)
7. [Modo sin rastro (PC prestada)](#-modo-sin-rastro-pc-prestada)
8. [Integración con VS Code (Continue)](#-integración-con-vs-code-continue)
9. [API local compatible con OpenAI](#-api-local-compatible-con-openai)
10. [Solución de problemas](#-solución-de-problemas)
11. [Privacidad, seguridad y Git](#-privacidad-seguridad-y-git)
12. [Créditos y agradecimientos](#-créditos-y-agradecimientos)
13. [Licencia](#-licencia)
14. [Autor](#-autor)

---

## ✨ Características

- **Multiplataforma:** comparte la misma carpeta `models/` entre Windows y Linux (Ubuntu) sin duplicar archivos `.gguf`.
- **Independiente de la unidad:** funciona sin importar si el disco monta en `D:`, `E:`, `F:` o `/media/$USER/<disco>`.
- **Comando global `ia`:** consulta el estado, arranca, detiene y envía preguntas desde PowerShell (`configs/powershell-profile.ps1`) y Bash (`configs/bashrc-ia.sh`).
- **Detección automática de aceleración:** evalúa y selecciona en orden `cuda12` (NVIDIA) → `vulkan` (Intel / AMD) → `cpu` (`-ngl 0`).
- **Modo sin rastro (PC prestada):** se ejecuta directo desde `scripts/` sin modificar `$PROFILE`, `~/.bashrc`, `.gitconfig` ni configuraciones de VS Code.
- **API local estándar:** levanta `llama-server` en `http://127.0.0.1:8080/v1`, compatible con clientes OpenAI.
- **Integración con VS Code:** incluye plantilla lista para la extensión **Continue** en `configs/continue-config.yaml`.
- **100 % offline y privado:** una vez copiados los binarios y modelos, ningún prompt ni dato sale de tu equipo.

---

## 📋 Requisitos mínimos y recomendados

### Hardware (Windows y Linux)

| Componente | Mínimo | Recomendado | Notas |
| :--- | :--- | :--- | :--- |
| **Arquitectura CPU** | x86_64 (64-bit) | x86_64 moderna (AVX2) | AVX2 mejora notablemente el rendimiento en modo `cpu` |
| **RAM** | 8 GB | 16 GB o más | Para modelos ~3B–4B (Q4) bastan 8 GB; para ~7B–8B conviene 16 GB |
| **Almacenamiento** | 5–10 GB libres | SSD externo USB 3.0+ (20 GB+ libres) | Un USB 2.0 funciona, pero la carga inicial del modelo será lenta |
| **GPU / VRAM** | No requerida (modo `cpu`) | NVIDIA (4 GB+ VRAM, CUDA 12) o Intel/AMD (Vulkan) | Permite descarga total de capas (`-ngl 999`) |
| **Sistema de archivos** | exFAT o NTFS | exFAT (si alternas Windows y Linux) | Permite leer/escribir modelos y scripts en ambos SO sin permisos complejos |

### Software — Windows

- **Sistema operativo:** Windows 10 o Windows 11 (64-bit).
- **Shell:** PowerShell 5.1+ (preinstalado) o PowerShell 7+.
- **Binarios requeridos:** `llama-server.exe` en `bin\cuda12\`, `bin\vulkan\` o `bin\cpu\`.
- **Para modo NVIDIA (`cuda12`):** controladores NVIDIA actualizados y las 3 DLL de `vendor\win-llama-cuda12-vendor-v2` de LM Studio (`cudart64_12.dll`, `cublas64_12.dll`, `cublasLt64_12.dll`) dentro de `bin\cuda12\`.
- **Para modo `vulkan`:** controladores gráficos Intel/AMD/NVIDIA con soporte Vulkan.
- **Permisos de ejecución:** si PowerShell bloquea `Preguntar.ps1`, puedes ejecutarlo con `-ExecutionPolicy Bypass`.

### Software — Linux / Ubuntu

- **Sistema operativo:** Ubuntu 22.04 / 24.04 (64-bit) u otra distribución Linux moderna.
- **Shell:** Bash.
- **Dependencias del sistema:** `curl` y `jq`.
- **Binarios requeridos:** ejecutable `llama-server` (con permisos `+x`) en `bin/linux/{cuda12,vulkan,cpu}/`.
- **Librerías gráficas (opcional):** drivers NVIDIA/CUDA para `cuda12` o `libvulkan1` / drivers Mesa para `vulkan`.

---

## 📁 Estructura del proyecto

```text
ia-portatil/
├── scripts/
│   ├── IA-Portatil.bat          # Lanzador principal para Windows (doble clic o CLI)
│   ├── Preguntar.ps1            # Cliente de consultas rápidas en PowerShell
│   ├── ia.cmd                   # Atajo de consola para Windows (CMD / PowerShell)
│   ├── ia-portatil.sh           # Lanzador principal para Linux / Ubuntu
│   └── preguntar.sh             # Cliente de consultas rápidas en Bash
├── configs/
│   ├── powershell-profile.ps1   # Función global 'ia' para PowerShell ($PROFILE)
│   ├── bashrc-ia.sh             # Función global 'ia' para Bash (~/.bashrc)
│   └── continue-config.yaml     # Plantilla para la extensión Continue en VS Code
├── bin/                         # [Ignorado por Git] Binarios de llama-server
│   ├── cuda12/                  # Windows NVIDIA + DLLs de CUDA 12
│   ├── vulkan/                  # Windows Intel / AMD (Vulkan)
│   ├── cpu/                     # Windows CPU
│   └── linux/
│       ├── cuda12/              # Linux NVIDIA (llama-server + .so si aplica)
│       ├── vulkan/              # Linux Intel / AMD (Vulkan)
│       └── cpu/                 # Linux CPU
├── models/                      # [Ignorado por Git] Modelos .gguf compartidos
├── .gitignore                   # Excluye .gguf, .exe, .dll, .so y temporales
├── LICENSE                      # Licencia MIT
└── README.md
