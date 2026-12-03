# Registra (o quita con -Quitar) la tarea de Windows «Ser propietario» que ejecuta scripts/arranque.ps1 al iniciar sesión.
param([switch]$Quitar)
$nombre = 'Ser propietario'
if ($Quitar) { Unregister-ScheduledTask -TaskName $nombre -Confirm:$false; 'Tarea quitada'; exit }
$script = Join-Path $PSScriptRoot 'arranque.ps1'
$accion = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$cuando = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$opciones = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit 0
Register-ScheduledTask -TaskName $nombre -Action $accion -Trigger $cuando -Settings $opciones -Description 'Arranca Docker, la app y Chrome en segundo plano para el escaneo diario' -Force | Out-Null
"Tarea «$nombre» registrada: se ejecuta al iniciar sesión"
