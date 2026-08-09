# ============================================================
# Setup-PSLogging.ps1
# Kaam: PowerShell ka har session automatically log ho
#       Commands + Output dono save hote hain
# Chalane ka tarika: PowerShell ko Admin mode mein chalao
#                   phir:  .\Setup-PSLogging.ps1
# ============================================================

# ── Step 1: Log folder banao ─────────────────────────────────
$LogPath = "C:\PS_Logs"

if (-not (Test-Path $LogPath)) {
    New-Item -ItemType Directory -Path $LogPath | Out-Null
    Write-Host "✅ Log folder bana: $LogPath" -ForegroundColor Green
} else {
    Write-Host "📁 Log folder pehle se hai: $LogPath" -ForegroundColor Cyan
}

# ── Step 2: PowerShell Profile file ka path pata karo ────────
$ProfilePath = $PROFILE

Write-Host "`n📄 Profile path: $ProfilePath" -ForegroundColor Yellow

# Profile file exist nahi karta to create karo
if (-not (Test-Path $ProfilePath)) {
    New-Item -ItemType File -Path $ProfilePath -Force | Out-Null
    Write-Host "✅ Profile file nayi bani." -ForegroundColor Green
} else {
    Write-Host "📄 Profile file pehle se hai." -ForegroundColor Cyan
}

# ── Step 3: Logging code profile mein add karo ───────────────
$LoggingCode = @'

# ── Auto Session Logging (Setup-PSLogging.ps1 dwara add kiya) ──
$LogPath = "C:\PS_Logs"
if (-not (Test-Path $LogPath)) { New-Item -ItemType Directory -Path $LogPath | Out-Null }

# Har session ki alag log file banti hai (date + time ke saath)
$SessionLog = "$LogPath\session_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').txt"
Start-Transcript -Path $SessionLog -Append

# History incremental save hoti rahe
Set-PSReadLineOption -HistorySaveStyle SaveIncrementally

Write-Host "📝 Session log save ho raha hai: $SessionLog" -ForegroundColor DarkGray
# ── Auto Session Logging End ────────────────────────────────────
'@

# Pehle check karo kahin pehle se add to nahi hai
$ExistingContent = Get-Content $ProfilePath -Raw -ErrorAction SilentlyContinue

if ($ExistingContent -like "*Auto Session Logging*") {
    Write-Host "`n⚠️  Logging code profile mein pehle se hai. Dobara add nahi kiya." -ForegroundColor Yellow
} else {
    Add-Content -Path $ProfilePath -Value $LoggingCode
    Write-Host "✅ Logging code profile mein add ho gaya." -ForegroundColor Green
}

# ── Step 4: Execution Policy check aur fix ───────────────────
Write-Host "`n🔍 Execution Policy check ho rahi hai..." -ForegroundColor Yellow

$Policy = Get-ExecutionPolicy -Scope CurrentUser

if ($Policy -eq "Restricted" -or $Policy -eq "Undefined") {
    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Write-Host "✅ Execution Policy set ki: RemoteSigned" -ForegroundColor Green
} else {
    Write-Host "✅ Execution Policy theek hai: $Policy" -ForegroundColor Green
}

# ── Step 5: Abhi ka session bhi log karo ─────────────────────
Write-Host "`n📝 Abhi ka session bhi log ho raha hai..." -ForegroundColor Yellow

$CurrentLog = "$LogPath\session_$(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss').txt"
Start-Transcript -Path $CurrentLog -Append -ErrorAction SilentlyContinue

# ── Step 6: Summary ──────────────────────────────────────────
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  ✅ Setup Complete!                        " -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Log folder  : C:\PS_Logs"
Write-Host "  Log format  : session_YYYY-MM-DD_HH-mm-ss.txt"
Write-Host "  Kya save    : Commands + Output dono"
Write-Host "  Kab se      : Ab se har naya PowerShell session"
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "`n📂 Logs dekhne ke liye:" -ForegroundColor Yellow
Write-Host "   explorer C:\PS_Logs" -ForegroundColor White
Write-Host "`n🔄 PowerShell band karo aur dobara kholo." -ForegroundColor Yellow
