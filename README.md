# IA Portatil (Windows)

Entorno local y portatil para ejecutar modelos **LLM en formato .gguf** desde un disco externo o USB en cualquier PC con Windows, **sin depender de la letra de la unidad (D:, E:, F:) ni de tener GPU NVIDIA**.

## Caracteristicas

- **Comando global `ia`:** panel de estado, arranque, parada y consultas desde PowerShell (`ia`, `ia start`, `ia start cpu`, `ia stop`, `ia "pregunta"`).
- **Deteccion automatica de hardware:** elige `cuda12` (NVIDIA) -> `vulkan` (Intel/AMD) -> `cpu` (`-ngl 0`).
- **Independiente de la letra del disco:** usa `%~dp0` y deteccion dinamica de unidad en PowerShell.
- **API local lista para usar:** levanta `llama-server.exe` en `http://127.0.0.1:8080/v1`.
- **Integracion con VS Code:** plantilla YAML incluida para la extension **Continue**.

## Estructura del proyecto

- README.md
- GUIA-PASO-A-PASO.txt
- .gitignore
- scripts/ (IA-Portatil.bat, Preguntar.ps1, ia.cmd)
- configs/ (continue-config.yaml, powershell-profile.ps1)
- bin/ (ignorado por Git: colocar cuda12, vulkan y cpu)
- models/ (ignorado por Git: colocar archivos .gguf)

## Compatibilidad de motores

| Equipo | Motor elegido | Comando |
| :--- | :--- | :--- |
| Con GPU NVIDIA (nvcuda.dll) | bin\cuda12 | ia start o scripts\IA-Portatil.bat |
| Sin NVIDIA (Intel / AMD) | bin\vulkan | ia start o scripts\IA-Portatil.bat |
| Cualquier CPU (modo seguro) | bin\cpu | ia start cpu o scripts\IA-Portatil.bat cpu |

## Inicio rapido

1. Copia los motores `cuda12`, `vulkan` y `cpu` en `bin\` (ver `GUIA-PASO-A-PASO.txt`).
2. Coloca tus modelos `.gguf` dentro de `models\`.
3. Instala la funcion global desde `configs\powershell-profile.ps1` en tu `C:\Users\JJMFK\OneDrive\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`.
4. Usa `ia` para ver el hardware detectado, `ia start` para arrancar y `ia "Hola"` para preguntar.
5. Para conectar **VS Code**, copia `configs\continue-config.yaml` a `%USERPROFILE%\.continue\config.yaml`.
