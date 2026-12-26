function Get-IAInfo {
    $root = Get-PSDrive -PSProvider FileSystem |
        ForEach-Object {
            $p1 = Join-Path $_.Root "ia-portatil"
            if (Test-Path (Join-Path $p1 "scripts\Preguntar.ps1")) { $p1 }
        } | Select-Object -First 1

    $hasNvidia = Test-Path "$env:SystemRoot\System32\nvcuda.dll"
    $gpus = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Name

    $motor = "cpu"
    $ngl = 0
    if ($root) {
        if ($hasNvidia -and (Test-Path "$root\bin\cuda12\llama-server.exe")) {
            $motor = "cuda12"; $ngl = 999
        } elseif (Test-Path "$root\bin\vulkan\llama-server.exe") {
            $motor = "vulkan"; $ngl = 999
        }
    }

    $serverRunning = $false
    try {
        $null = Invoke-RestMethod -Uri "http://127.0.0.1:8080/health" -TimeoutSec 1 -ErrorAction Stop
        $serverRunning = $true
    } catch {}

    [PSCustomObject]@{
        Root          = $root
        HasNvidia     = $hasNvidia
        GPUs          = ($gpus -join " | ")
        Motor         = $motor
        NGL           = $ngl
        ServerRunning = $serverRunning
    }
}

function ia {
    param(
        [Parameter(Position=0)][string]$Accion = "status",
        [Parameter(Position=1)][string]$Extra = ""
    )

    $info = Get-IAInfo

    if (-not $info.Root) {
        Write-Host "[ERROR] No se encontro la carpeta ia-portatil en ninguna unidad." -ForegroundColor Red
        return
    }

    switch ($Accion.ToLower()) {
        "status" {
            Write-Host "`n=== IA PORTATIL ===" -ForegroundColor Cyan
            Write-Host "Unidad / Ruta : $($info.Root)"
            Write-Host "GPU detectada : $($info.GPUs)"
            Write-Host "NVIDIA CUDA   : $(if ($info.HasNvidia) { 'Si (nvcuda.dll)' } else { 'No' })"
            Write-Host "Motor optimo  : $($info.Motor.ToUpper()) (-ngl $($info.NGL))" -ForegroundColor Green
            Write-Host "Servidor 8080 : $(if ($info.ServerRunning) { 'ACTIVO' } else { 'Detenido' })" -ForegroundColor $(if ($info.ServerRunning) { 'Green' } else { 'Yellow' })

            $models = Get-ChildItem "$($info.Root)\models" -Filter *.gguf -Recurse -ErrorAction SilentlyContinue
            Write-Host "Modelos (.gguf): $($models.Count) encontrado(s)"
            Write-Host "`nComandos: ia status | ia start | ia start cpu | ia stop | ia `"tu pregunta`"`n" -ForegroundColor DarkGray
        }
        "start" {
            $bat = Join-Path $info.Root "scripts\IA-Portatil.bat"
            if ($Extra -eq "cpu") {
                Write-Host "Iniciando IA Portatil en modo CPU forzado..." -ForegroundColor Yellow
                Start-Process -FilePath "cmd.exe" -ArgumentList "/k `"$bat`" cpu"
            } else {
                Write-Host "Iniciando IA Portatil con motor automatico ($($info.Motor.ToUpper()))..." -ForegroundColor Green
                Start-Process -FilePath "cmd.exe" -ArgumentList "/k `"$bat`""
            }
        }
        "stop" {
            $proc = Get-Process -Name "llama-server" -ErrorAction SilentlyContinue
            if ($proc) {
                $proc | Stop-Process -Force
                Write-Host "Servidor IA detenido correctamente." -ForegroundColor Green
            } else {
                Write-Host "El servidor no estaba ejecutandose." -ForegroundColor Yellow
            }
        }
        default {
            if (-not $info.ServerRunning) {
                Write-Host "[AVISO] El servidor no responde en 127.0.0.1:8080. Usa 'ia start' primero." -ForegroundColor Yellow
                return
            }
            $script = Join-Path $info.Root "scripts\Preguntar.ps1"
            & $script $Accion
        }
    }
}
