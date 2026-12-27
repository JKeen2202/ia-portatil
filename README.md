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

1. [Características](#caracteristicas)
2. [Requisitos mínimos y recomendados](#requisitos-minimos-y-recomendados)
3. [Estructura del proyecto](#estructura-del-proyecto)
4. [Compatibilidad de motores](#compatibilidad-de-motores)
5. [Guía paso a paso: descargar, extraer y ejecutar](#guia-paso-a-paso)
   - [En Windows (10 / 11)](#en-windows)
   - [En Linux / Ubuntu](#en-linux)
6. [Referencia de comandos (`ia`)](#referencia-de-comandos)
7. [Modo sin rastro (PC prestada)](#modo-sin-rastro)
8. [Integración con VS Code (Continue)](#integracion-con-vs-code)
9. [API local compatible con OpenAI](#api-local)
10. [Solución de problemas](#solucion-de-problemas)
11. [Privacidad, seguridad y Git](#privacidad-seguridad-y-git)
12. [Créditos y agradecimientos](#creditos-y-agradecimientos)
13. [Licencia](#licencia)
14. [Autor](#autor)

---

<a id="caracteristicas"></a>
## Características

- **Multiplataforma:** comparte la misma carpeta `models/` entre Windows y Linux (Ubuntu) sin duplicar archivos `.gguf`.
- **Independiente de la unidad:** funciona sin importar si el disco monta en `D:`, `E:`, `F:` o `/media/$USER/<disco>`.
- **Comando global `ia`:** consulta el estado, arranca, detiene y envía preguntas desde PowerShell (`configs/powershell-profile.ps1`) y Bash (`configs/bashrc-ia.sh`).
- **Detección automática de aceleración:** evalúa y selecciona en orden `cuda12` (NVIDIA) → `vulkan` (Intel / AMD) → `cpu` (`-ngl 0`).
- **Modo sin rastro (PC prestada):** se ejecuta directo desde `scripts/` sin modificar `$PROFILE`, `~/.bashrc`, `.gitconfig` ni configuraciones de VS Code.
- **API local estándar:** levanta `llama-server` en `http://127.0.0.1:8080/v1`, compatible con clientes OpenAI.
- **Integración con VS Code:** incluye plantilla lista para la extensión **Continue** en `configs/continue-config.yaml`.
- **100 % offline y privado:** una vez copiados los binarios y modelos, ningún prompt ni dato sale de tu equipo.

---

<a id="requisitos-minimos-y-recomendados"></a>
## Requisitos mínimos y recomendados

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

<a id="estructura-del-proyecto"></a>
## Estructura del proyecto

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
```

---

<a id="compatibilidad-de-motores"></a>
## Compatibilidad de motores

| Equipo / GPU | Motor | Parámetro GPU | Windows | Linux / Ubuntu |
| :--- | :--- | :--- | :--- | :--- |
| **NVIDIA** | `cuda12` | `-ngl 999` | `ia start` / `scripts\IA-Portatil.bat` | `ia start` / `bash scripts/ia-portatil.sh` |
| **Intel / AMD** | `vulkan` | `-ngl 999` | `ia start` / `scripts\IA-Portatil.bat` | `ia start` / `bash scripts/ia-portatil.sh` |
| **Sin GPU / Respaldo** | `cpu` | `-ngl 0` | `ia start cpu` / `scripts\IA-Portatil.bat cpu` | `ia start cpu` / `bash scripts/ia-portatil.sh cpu` |

---

<a id="guia-paso-a-paso"></a>
## Guía paso a paso: descargar, extraer y ejecutar

Si nunca has usado el proyecto, sigue estos pasos desde cero según tu sistema operativo.

<a id="en-windows"></a>
### En Windows (10 / 11)

#### 1. Descargar o extraer el repositorio
- **Opción A — Descarga en ZIP (sin Git):**
  1. En GitHub, haz clic en el botón verde **`Code`** → **`Download ZIP`**.
  2. Haz clic derecho sobre `ia-portatil-main.zip` → **`Extraer todo...`**.
  3. Elige la raíz de tu disco externo o USB (por ejemplo, `F:\`) y renombra `ia-portatil-main` a `ia-portatil` (`F:\ia-portatil`).
- **Opción B — Con Git:**
  ```powershell
  cd F:\
  git clone [https://github.com/JKeen2202/ia-portatil.git](https://github.com/JKeen2202/ia-portatil.git)
  cd ia-portatil
  ```

#### 2. Colocar los binarios y modelos (solo la primera vez)
1. Copia los binarios de `llama-server.exe` en `bin\cuda12\`, `bin\vulkan\` o `bin\cpu\`.
2. **Si tienes GPU NVIDIA**, copia también en `bin\cuda12\` las 3 DLL de `vendor\win-llama-cuda12-vendor-v2` de LM Studio:
   - `cudart64_12.dll`
   - `cublas64_12.dll`
   - `cublasLt64_12.dll`
3. Copia al menos un modelo `.gguf` dentro de `models\`.

#### 3. Ejecutar el servidor
- **Con doble clic (lo más sencillo):**
  1. Abre la carpeta `scripts\`.
  2. Haz doble clic en **`IA-Portatil.bat`**.
  3. Espera a que termine de cargar el modelo y muestre el servidor escuchando en `http://127.0.0.1:8080`.
  4. **No cierres esa ventana** mientras uses la IA.
- **Desde PowerShell o CMD:**
  ```powershell
  cd F:\ia-portatil
  .\scripts\IA-Portatil.bat        # Automático (cuda12 -> vulkan -> cpu)
  .\scripts\IA-Portatil.bat cpu    # Forzar modo CPU
  ```

#### 4. Hacer tu primera pregunta
Abre **otra ventana** de PowerShell y ejecuta:
```powershell
cd F:\ia-portatil
powershell -ExecutionPolicy Bypass -File .\scripts\Preguntar.ps1 "Hola, ¿qué modelo eres?"
```

#### 5. Opcional: instalar el comando global `ia`
```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path$PROFILE -Force | Out-Null }
Get-Content .\configs\powershell-profile.ps1 | Add-Content $PROFILE
. $PROFILE
```

#### 6. Cerrar correctamente
Ve a la ventana donde corre `llama-server` y presiona **`Ctrl + C`** (o ciérrala), o ejecuta **`ia stop`** si instalaste el comando global.

---

<a id="en-linux"></a>
### En Linux / Ubuntu

#### 1. Descargar o extraer el repositorio
- **Opción A — Descarga en ZIP:**
  1. En GitHub, descarga el archivo desde **`Code`** → **`Download ZIP`**.
  2. Extrae el contenido en tu unidad externa (ajusta la ruta de montaje):
     ```bash
     unzip ~/Downloads/ia-portatil-main.zip -d /media/$USER/tu-unidad/
     mv /media/$USER/tu-unidad/ia-portatil-main /media/$USER/tu-unidad/ia-portatil
     cd /media/$USER/tu-unidad/ia-portatil
     ```
- **Opción B — Con Git:**
  ```bash
  cd /media/$USER/tu-unidad/
  git clone [https://github.com/JKeen2202/ia-portatil.git](https://github.com/JKeen2202/ia-portatil.git)
  cd ia-portatil
  ```

#### 2. Instalar dependencias, copiar archivos y dar permisos (solo la primera vez)
1. Instala `curl` y `jq`:
   ```bash
   sudo apt update && sudo apt install -y curl jq
   ```
2. Coloca los ejecutables `llama-server` de Linux en `bin/linux/cuda12/`, `bin/linux/vulkan/` o `bin/linux/cpu/`.
3. Coloca tu modelo `.gguf` en `models/`.
4. Da permisos de ejecución a los binarios y scripts:
   ```bash
   chmod +x bin/linux/*/llama-server scripts/*.sh
   ```

#### 3. Ejecutar el servidor
```bash
bash scripts/ia-portatil.sh        # Automático (cuda12 -> vulkan -> cpu)
# o para forzar modo CPU:
bash scripts/ia-portatil.sh cpu
```
Espera a que el modelo cargue y quede activo en `http://127.0.0.1:8080`. Deja esa terminal abierta.

#### 4. Hacer tu primera pregunta
Abre una **segunda terminal**, entra a la carpeta y ejecuta:
```bash
cd /media/$USER/tu-unidad/ia-portatil
bash scripts/preguntar.sh "Hola, confirma que funcionas en local"
```

#### 5. Opcional: instalar el comando global `ia`
```bash
cat configs/bashrc-ia.sh >> ~/.bashrc && source ~/.bashrc
```

#### 6. Cerrar correctamente
Presiona **`Ctrl + C`** en la terminal del servidor o ejecuta **`ia stop`** si tienes el comando global.

---

<a id="referencia-de-comandos"></a>
## Referencia de comandos (`ia`)

Una vez cargado `configs/powershell-profile.ps1` (Windows) o `configs/bashrc-ia.sh` (Linux):

| Comando | Acción |
| :--- | :--- |
| `ia start` | Inicia `llama-server` eligiendo automáticamente `cuda12` → `vulkan` → `cpu` |
| `ia start cpu` | Fuerza el arranque en modo CPU (`-ngl 0`), útil para equipos sin GPU compatible o para pruebas |
| `ia status` | Comprueba si el servidor está activo en `http://127.0.0.1:8080/health` |
| `ia stop` | Detiene el proceso `llama-server` en ejecución |
| `ia "Tu pregunta"` | Envía una consulta rápida al modelo cargado y muestra la respuesta en consola |

---

<a id="modo-sin-rastro"></a>
## Modo sin rastro (PC prestada)

Si conectas tu disco externo en una computadora que no es tuya, **no necesitas tocar `$PROFILE`, `~/.bashrc`, `.gitconfig` ni VS Code**:

- **Windows:**
  ```cmd
  scripts\IA-Portatil.bat
  powershell -ExecutionPolicy Bypass -File scripts\Preguntar.ps1 "Hola"
  ```
- **Linux:**
  ```bash
  bash scripts/ia-portatil.sh
  bash scripts/preguntar.sh "Hola"
  ```

Al terminar, cierra la ventana del servidor y desconecta la unidad externa de forma segura.

---

<a id="integracion-con-vs-code"></a>
## Integración con VS Code (Continue)

1. Instala la extensión **Continue** en Visual Studio Code.
2. Copia `configs/continue-config.yaml` a:
   - **Windows:** `%USERPROFILE%\.continue\config.yaml`
   - **Linux / macOS:** `~/.continue/config.yaml`
3. Con `llama-server` corriendo en `127.0.0.1:8080`, abre Continue con **`Ctrl + L`**.
4. Selecciona el modelo **IA Local (127.0.0.1:8080)** en el selector inferior.

---

<a id="api-local"></a>
## API local compatible con OpenAI

El servidor escucha por defecto únicamente en localhost (`127.0.0.1:8080`).

### Endpoints principales
- `GET http://127.0.0.1:8080/health` — Estado del servidor.
- `GET http://127.0.0.1:8080/v1/models` — Lista del modelo cargado.
- `POST http://127.0.0.1:8080/v1/chat/completions` — Completaciones de chat.

### Prueba rápida con `curl` (Linux / Windows)
```bash
curl [http://127.0.0.1:8080/health](http://127.0.0.1:8080/health)

curl -s [http://127.0.0.1:8080/v1/chat/completions](http://127.0.0.1:8080/v1/chat/completions) \
  -H "Content-Type: application/json" \
  -d '{
    "model": "local",
    "messages": [{"role": "user", "content": "Resume que es un tunel GRE en 2 lineas"}]
  }' | jq -r '.choices[0].message.content'
```

### Prueba rápida con PowerShell (Windows)
```powershell
Invoke-RestMethod [http://127.0.0.1:8080/health](http://127.0.0.1:8080/health)

$body = @{
    model    = "local"
    messages = @(@{ role = "user"; content = "Hola, confirma que respondes en local." })
} | ConvertTo-Json -Depth 5

(Invoke-RestMethod -Uri "[http://127.0.0.1:8080/v1/chat/completions](http://127.0.0.1:8080/v1/chat/completions)" `
    -Method Post -ContentType "application/json" -Body $body).choices[0].message.content
```

---

<a id="solucion-de-problemas"></a>
## Solución de problemas

| Problema | Causa probable | Solución |
| :--- | :--- | :--- |
| **`cuda12` no arranca en Windows** | Faltan las DLL de CUDA 12 o el driver NVIDIA es antiguo | Verifica que `cudart64_12.dll`, `cublas64_12.dll` y `cublasLt64_12.dll` estén en `bin\cuda12\`. Actualiza el driver o prueba `ia start cpu`. |
| **Error `Permission denied` en Linux** | Falta permiso de ejecución en scripts o binarios | Ejecuta `chmod +x bin/linux/*/llama-server scripts/*.sh`. |
| **`jq: command not found` o `curl` falla** | Dependencias no instaladas en Ubuntu | Ejecuta `sudo apt update && sudo apt install -y curl jq`. |
| **`ia status` no responde** | El modelo sigue cargando o el puerto `8080` está ocupado | Espera unos segundos (sobre todo en USB lento) o cierra otro proceso que use el puerto `8080`. |
| **PowerShell bloquea `Preguntar.ps1`** | Política de ejecución restrictiva | Usa `powershell -ExecutionPolicy Bypass -File scripts\Preguntar.ps1 "Hola"`. |
| **Respuesta muy lenta** | Ejecutando en CPU o modelo muy grande para la RAM | Prueba un modelo cuantizado más liviano (ej. Q4 de ~3B–4B) o verifica que esté usando `cuda12` / `vulkan`. |
| **La unidad externa no arranca scripts en Linux** | Montaje con opción `noexec` | Ejecuta siempre con `bash scripts/ia-portatil.sh` o remonta con permisos de ejecución. |

---

<a id="privacidad-seguridad-y-git"></a>
## Privacidad, seguridad y Git

- **Solo escucha en local (`127.0.0.1`):** ningún otro equipo de tu LAN o Wi-Fi puede acceder a tu servidor por defecto.
- **Sin telemetría:** las conversaciones se procesan 100 % en tu hardware.
- **Repositorio ligero:** los modelos `.gguf` y los binarios (`.exe`, `.dll`, `.so`) están excluidos en `.gitignore` para no romper los límites de GitHub.

---

<a id="creditos-y-agradecimientos"></a>
## Créditos y agradecimientos

- **[llama.cpp](https://github.com/ggml-org/llama.cpp)** — Motor de inferencia local (`llama-server`) y soporte de formato `.gguf` para CUDA, Vulkan y CPU.
- **[LM Studio](https://lmstudio.ai/)** — Referencia y librerías de runtime `win-llama-cuda12-vendor-v2` utilizadas en Windows para aceleración NVIDIA CUDA 12.
- **[Continue](https://www.continue.dev/)** — Extensión de código abierto para integrar el servidor local en VS Code.
- **Comunidad Open Source de LLMs** — Por publicar modelos cuantizados en formato `.gguf` que permiten ejecutar IA de forma privada en hardware doméstico.

---

<a id="licencia"></a>
## Licencia

Este proyecto se distribuye bajo la **[Licencia MIT](LICENSE)**. Eres libre de usarlo, modificarlo y compartirlo, manteniendo el aviso de copyright correspondiente.

> **Nota:** Los binarios de `llama.cpp`, librerías de terceros (como DLL de NVIDIA/CUDA) y los modelos `.gguf` que descargues por separado se rigen por sus propias licencias individuales.

---

<a id="autor"></a>
## Autor

Desarrollado por **Jean Keen** ([@JKeen2202](https://github.com/JKeen2202)).
