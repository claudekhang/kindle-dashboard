# Cài job gửi mức dùng Claude lên dashboard Kindle: Task Scheduler chạy ngầm 10 phút/lần.
# Cách dùng: chuột phải file này -> Run with PowerShell
#   hoặc trong PowerShell:  powershell -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = 'Stop'
$Dir     = Split-Path -Parent $MyInvocation.MyCommand.Path
$UrlFile = Join-Path $env:USERPROFILE '.kindle-dashboard-url'
$Task    = 'Kindle Dashboard - Claude usage'

# 1. Lưu DATA_URL (chỉ hỏi lần đầu)
if (-not (Test-Path $UrlFile) -or -not (Get-Content -Raw $UrlFile).Trim()) {
    Write-Host 'Dán DATA_URL (link Web app Apps Script có ?token=...) rồi Enter. Chữ sẽ không hiện ra khi dán:'
    $sec = Read-Host -AsSecureString
    $url = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
    $url = ($url -replace '\s', '')
    if ($url -notmatch '^https://script\.google\.com/.+\?token=.+') {
        Write-Host '!! DATA_URL phải có dạng https://script.google.com/macros/s/.../exec?token=...'
        exit 1
    }
    [IO.File]::WriteAllText($UrlFile, $url)
    Write-Host "Đã lưu vào $UrlFile"
}

# 2. Đăng ký tác vụ: chạy khi đăng nhập + lặp lại mỗi 10 phút
$action   = New-ScheduledTaskAction -Execute 'wscript.exe' -Argument ('"{0}"' -f (Join-Path $Dir 'run_hidden.vbs'))
$repeat   = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 10)
$logon    = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName $Task -Action $action -Trigger $repeat, $logon -Settings $settings `
    -Description 'Gửi mức dùng Claude lên Apps Script cho dashboard Kindle' -Force | Out-Null
Write-Host "Đã cài tác vụ '$Task' (10 phút/lần)."

# 3. Chạy thử ngay
Write-Host 'Chạy thử...'
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Dir 'claude_usage.ps1')
Get-Content -Encoding UTF8 (Join-Path $Dir 'claude_usage.log') -Tail 3
Write-Host ''
Write-Host 'Thấy dòng "OK {...five_hour..." là thành công.'
