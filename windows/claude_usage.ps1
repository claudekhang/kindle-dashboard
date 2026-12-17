# Lấy mức dùng Claude (phiên 5 giờ, giới hạn tuần, Fable) rồi gửi lên Apps Script để dashboard Kindle hiển thị.
# Chạy trên máy Windows đã cài và đăng nhập Claude Code (lệnh `claude`). Task Scheduler gọi 10 phút/lần.
# Lưu ý: địa chỉ lấy mức dùng là địa chỉ nội bộ Claude Code dùng, chưa được công bố, có thể đổi bất cứ lúc nào.

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Dir      = Split-Path -Parent $MyInvocation.MyCommand.Path
$Log      = Join-Path $Dir 'claude_usage.log'
$UrlFile  = Join-Path $env:USERPROFILE '.kindle-dashboard-url'   # chứa DATA_URL (link Web app + ?token=...)
$Stamp    = Join-Path $Dir '.last_refresh'
$ConfDir  = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$CredFile = Join-Path $ConfDir '.credentials.json'

function Write-Log($msg) {
    $line = "{0} {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Add-Content -Path $Log -Value $line -Encoding UTF8
    $all = @(Get-Content -Path $Log -Encoding UTF8)
    if ($all.Count -gt 500) { $all[-500..-1] | Set-Content -Path $Log -Encoding UTF8 }
}

function Get-ClaudeToken {
    if (-not (Test-Path $CredFile)) { return $null }
    try { return (Get-Content -Raw -Encoding UTF8 $CredFile | ConvertFrom-Json).claudeAiOauth.accessToken } catch { return $null }
}

function Get-Usage($token) {
    # Trả về @{ Code = <mã HTTP>; Body = <JSON> }
    try {
        $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 20 -Uri 'https://api.anthropic.com/api/oauth/usage' -Headers @{
            'Authorization'  = "Bearer $token"
            'anthropic-beta' = 'oauth-2025-04-20'
        } -ContentType 'application/json'
        return @{ Code = [int]$r.StatusCode; Body = $r.Content }
    } catch {
        $code = 0
        if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
        return @{ Code = $code; Body = '' }
    }
}

$DataUrl = if (Test-Path $UrlFile) { (Get-Content -Raw $UrlFile).Trim() } else { '' }
if (-not $DataUrl) { Write-Log "Thiếu file $UrlFile (chạy lại install.ps1)"; exit 1 }

$token = Get-ClaudeToken
if (-not $token) { Write-Log "Không đọc được token Claude Code ($CredFile). Mở PowerShell, gõ claude để đăng nhập."; exit 1 }
$res = Get-Usage $token

# Token hết hạn -> chạy Claude Code 1 lệnh rất ngắn để nó tự làm mới token (tối đa 1 lần/giờ)
if ($res.Code -eq 401) {
    $old = (Test-Path $Stamp) -and (((Get-Date) - (Get-Item $Stamp).LastWriteTime).TotalSeconds -lt 3600)
    if (-not $old) {
        Set-Content -Path $Stamp -Value (Get-Date)
        Write-Log 'Token hết hạn, làm mới bằng claude -p'
        $claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
        if (-not $claude) { $claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe' }
        try { & $claude -p 'ok' --max-turns 1 *> $null } catch {}
        $token = Get-ClaudeToken
        $res = Get-Usage $token
    }
}

if ($res.Code -ne 200) { Write-Log "Lấy mức dùng thất bại (HTTP $($res.Code))"; exit 1 }

try {
    $post = Invoke-WebRequest -UseBasicParsing -TimeoutSec 30 -Method Post -Uri $DataUrl `
        -ContentType 'application/json' -Body ([Text.Encoding]::UTF8.GetBytes($res.Body))
    $txt = $post.Content
} catch { $txt = "$_" }

$short = ($res.Body -replace '\s', '')
if ($short.Length -gt 160) { $short = $short.Substring(0, 160) }
if ($txt -match '"ok":\s*true') { Write-Log "OK $short" }
else {
    if ($txt.Length -gt 160) { $txt = $txt.Substring(0, 160) }
    Write-Log "Gửi lên Apps Script lỗi: $txt"
}
