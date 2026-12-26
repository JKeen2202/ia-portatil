ia() {
    local root=""
    local candidate
    for candidate in /media/"$USER"/*/ia-portatil /mnt/*/ia-portatil; do
        if [[ -f "$candidate/scripts/ia-portatil.sh" ]]; then
            root="$candidate"
            break
        fi
    done

    if [[ -z "$root" ]]; then
        echo "[ERROR] No se encontro la carpeta ia-portatil en ninguna unidad montada."
        return 1
    fi

    case "${1:-status}" in
        status)
            local motor="cpu" ngl=0
            if command -v nvidia-smi >/dev/null 2>&1 && [[ -x "$root/bin/linux/cuda12/llama-server" ]]; then
                motor="cuda12"; ngl=999
            elif [[ -x "$root/bin/linux/vulkan/llama-server" ]]; then
                motor="vulkan"; ngl=999
            fi
            local srv="Detenido"
            curl -sf --max-time 1 http://127.0.0.1:8080/health >/dev/null 2>&1 && srv="ACTIVO"
            echo -e "\n=== IA PORTATIL (LINUX) ==="
            echo "Ruta          : $root"
            echo "Motor optimo  : ${motor^^} (-ngl $ngl)"
            echo "Servidor 8080 : $srv"
            echo "Modelos (.gguf): $(find "$root/models" -iname '*.gguf' 2>/dev/null | wc -l) encontrado(s)"
            echo -e "\nComandos: ia status | ia start | ia start cpu | ia stop | ia \"tu pregunta\"\n"
            ;;
        start)
            if [[ "${2:-}" == "cpu" ]]; then
                bash "$root/scripts/ia-portatil.sh" cpu
            else
                bash "$root/scripts/ia-portatil.sh"
            fi
            ;;
        stop)
            pkill -f "llama-server" && echo "Servidor IA detenido." || echo "El servidor no estaba ejecutandose."
            ;;
        *)
            bash "$root/scripts/preguntar.sh" "$*"
            ;;
    esac
}