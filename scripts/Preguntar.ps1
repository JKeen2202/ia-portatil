param(
    [Parameter(Mandatory, Position=0)]
    [string]$Pregunta,
    [string]$Url = "http://127.0.0.1:8080/v1/chat/completions"
)

$body = @{
    model    = "local-model"
    messages = @(
        @{ role = "user"; content = $Pregunta }
    )
} | ConvertTo-Json -Depth 5

$bytes = [System.Text.Encoding]::UTF8.GetBytes($body)

try {
    $resp = Invoke-RestMethod -Uri $Url -Method Post -ContentType "application/json; charset=utf-8" -Body $bytes
    Write-Output $resp.choices[0].message.content
} catch {
    Write-Host "[ERROR] No se pudo conectar con $Url. Asegurate de tener IA-Portatil.bat abierto." -ForegroundColor Red
}
