# runBatch.ps1  run a MATLAB script headless and stop that MATLAB as soon as its last line is in the log.
#   powershell -NoProfile -File devtools\runBatch.ps1 -Script C:\path\script.m -Log C:\path\run.log
# Why: after a full runValidation, matlab -batch idles 12-25 min (and longer) at shutdown, with no CPU use; quit force does not help
# (measured 2026-11-13). The results are complete once the script prints its end marker, so this stops only the processes it started
# (the launcher and its MATLAB child), never another MATLAB session. A script that ends early or fails exits on its own.
param([Parameter(Mandatory)][string]$Script, [Parameter(Mandatory)][string]$Log,
      [string]$Marker = 'ALL CHECKS PASSED|SOME CHECKS FAILED|END OF SCRIPT', [int]$GraceSeconds = 15)
$p = Start-Process -FilePath 'matlab' -ArgumentList '-batch', "run('$($Script -replace '\\','/')')" -RedirectStandardOutput $Log `
    -RedirectStandardError "$Log.err" -PassThru -NoNewWindow
while (-not $p.HasExited) {
    Start-Sleep -Seconds 5
    if ((Test-Path $Log) -and (Select-String -Path $Log -Pattern $Marker -Quiet)) {
        if (-not $p.WaitForExit($GraceSeconds * 1000)) {
            Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)" | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
            Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
            Add-Content $Log "runBatch: stopped MATLAB $GraceSeconds s after the end marker (shutdown wait)"
        }
        break
    }
}
Add-Content $Log ("runBatch: done " + (Get-Date -Format 'HH:mm:ss'))
