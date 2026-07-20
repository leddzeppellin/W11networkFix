# URL do script no GitHub (RAW)
$ScriptUrl = "https://raw.githubusercontent.com/leddzeppellin/W11networkFix/main/W11networkFix.ps1"

# Auto-elevacao para Administrador
# Funciona tanto rodando como arquivo local quanto via irm | iex
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    if ($PSCommandPath) {
        # Rodando como arquivo local
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    } else {
        # Rodando via irm | iex (na memoria) - baixa para temp e relanca elevado
        $tmp = Join-Path $env:TEMP "GeniusInfo_Reparador.ps1"
        Invoke-RestMethod -Uri $ScriptUrl -OutFile $tmp
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$tmp`"" -Verb RunAs
    }
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# Pasta de log e backup: Documentos\W11networkFix
# (funciona mesmo rodando via irm, pois nao depende do caminho do script)
$TS      = Get-Date -Format "yyyyMMdd_HHmmss"
$BaseDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) "W11networkFix"
$BkpDir  = Join-Path $BaseDir "backup_registro_$TS"
$LogFile = Join-Path $BaseDir "log_$TS.txt"
New-Item -ItemType Directory -Path $BkpDir -Force | Out-Null
"=== W11networkFix v2.1 - Log de $TS ===" | Out-File -FilePath $LogFile -Encoding UTF8

# Definicao dos passos
$Steps = @(
    @{ Label = "NetBIOS sobre TCP/IP";        Cmds = @(
        'wmic nicconfig where TcpipNetbiosOptions="0" call SetTcpipNetbios 1',
        'wmic nicconfig where TcpipNetbiosOptions="2" call SetTcpipNetbios 1'
    )},
    @{ Label = "SMB 1.0 / CIFS";             Cmds = @(
        "powershell -NoProfile -ExecutionPolicy Bypass -Command `"Enable-WindowsOptionalFeature -Online -FeatureName 'SMB1Protocol' -NoRestart`""
    )},
    @{ Label = "SMB Guest e Assinatura";      Cmds = @(
        'powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-SmbClientConfiguration -EnableInsecureGuestLogons $true -Force"',
        'powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-SmbClientConfiguration -RequireSecuritySignature $false -Force"',
        'powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-SmbServerConfiguration -RequireSecuritySignature $false -Force"',
        'reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation" /v "AllowInsecureGuestLogon" /t REG_DWORD /d 1 /f'
    )},
    @{ Label = "Perfil de rede (Particular)"; Cmds = @(
        'powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetConnectionProfile | Set-NetConnectionProfile -NetworkCategory Private"'
    )},
    @{ Label = "Compartilhamento sem senha";  Cmds = @(
        'reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "everyoneincludesanonymous" /t REG_DWORD /d 1 /f',
        'reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v "restrictanonymous" /t REG_DWORD /d 0 /f',
        'reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" /v "auth0" /t REG_DWORD /d 0 /f'
    )},
    @{ Label = "Firewall / Descoberta de Rede"; Cmds = @(
        'netsh advfirewall firewall set rule group="Descoberta de Rede" new enable=Yes',
        'netsh advfirewall firewall set rule group="Compartilhamento de Arquivo e Impressora" new enable=Yes'
    )},
    @{ Label = "Servicos automaticos";        Cmds = @(
        "sc config LanmanWorkstation start= auto",
        "sc config LanmanServer start= auto",
        "sc config fdPHost start= auto",
        "sc config FDResPub start= auto"
    )},
    @{ Label = "Cache DNS e Pilha IP";        Cmds = @(
        "ipconfig /flushdns",
        "netsh int ip reset"
    )}
)

# Cores
$BG       = [System.Drawing.Color]::FromArgb(18,  18,  18)
$BG2      = [System.Drawing.Color]::FromArgb(28,  28,  28)
$CYAN     = [System.Drawing.Color]::FromArgb(0,   191, 255)
$GREEN    = [System.Drawing.Color]::FromArgb(0,   230, 118)
$YELLOW   = [System.Drawing.Color]::FromArgb(255, 202,  40)
$GRAY     = [System.Drawing.Color]::FromArgb(80,   80,  80)
$LGRAY    = [System.Drawing.Color]::FromArgb(170, 170, 170)
$WHITE    = [System.Drawing.Color]::White
$BLUE_BTN = [System.Drawing.Color]::FromArgb(0,  120, 212)
$RED_BTN  = [System.Drawing.Color]::FromArgb(123,  16,  16)

$FONT_TITLE = New-Object System.Drawing.Font("Consolas", 16, [System.Drawing.FontStyle]::Bold)
$FONT_SUB   = New-Object System.Drawing.Font("Consolas",  8)
$FONT_STEP  = New-Object System.Drawing.Font("Consolas", 10)
$FONT_STAT  = New-Object System.Drawing.Font("Consolas", 10, [System.Drawing.FontStyle]::Bold)
$FONT_BTN   = New-Object System.Drawing.Font("Consolas", 11, [System.Drawing.FontStyle]::Bold)
$FONT_LOG   = New-Object System.Drawing.Font("Consolas",  8)

# Janela principal
$Form = New-Object System.Windows.Forms.Form
$Form.Text            = "Reparador de Rede - Genius Info"
$Form.Size            = New-Object System.Drawing.Size(540, 640)
$Form.StartPosition   = "CenterScreen"
$Form.BackColor       = $BG
$Form.FormBorderStyle = "FixedSingle"
$Form.MaximizeBox     = $false
$Form.Icon            = [System.Drawing.SystemIcons]::Shield

# Header
$LblTitle = New-Object System.Windows.Forms.Label
$LblTitle.Text      = "OTIMIZADOR DE REDE"
$LblTitle.Font      = $FONT_TITLE
$LblTitle.ForeColor = $CYAN
$LblTitle.BackColor = $BG
$LblTitle.TextAlign = "MiddleCenter"
$LblTitle.Size      = New-Object System.Drawing.Size(520, 38)
$LblTitle.Location  = New-Object System.Drawing.Point(10, 18)
$Form.Controls.Add($LblTitle)

$LblSub = New-Object System.Windows.Forms.Label
$LblSub.Text      = "GENIUS INFO  -  Windows 11 Network Repair Tool  v2.1"
$LblSub.Font      = $FONT_SUB
$LblSub.ForeColor = $GRAY
$LblSub.BackColor = $BG
$LblSub.TextAlign = "MiddleCenter"
$LblSub.Size      = New-Object System.Drawing.Size(520, 18)
$LblSub.Location  = New-Object System.Drawing.Point(10, 56)
$Form.Controls.Add($LblSub)

# Painel dos passos
$Panel = New-Object System.Windows.Forms.Panel
$Panel.BackColor  = $BG2
$Panel.Size       = New-Object System.Drawing.Size(500, 290)
$Panel.Location   = New-Object System.Drawing.Point(20, 82)
$Form.Controls.Add($Panel)

$NameLabels   = @()
$StatusLabels = @()
for ($i = 0; $i -lt $Steps.Count; $i++) {
    $y = 10 + $i * 33

    $numLbl = New-Object System.Windows.Forms.Label
    $numLbl.Text      = "[ $($i+1)/8 ]"
    $numLbl.Font      = $FONT_STEP
    $numLbl.ForeColor = $GRAY
    $numLbl.BackColor = $BG2
    $numLbl.Size      = New-Object System.Drawing.Size(60, 22)
    $numLbl.Location  = New-Object System.Drawing.Point(10, $y)
    $Panel.Controls.Add($numLbl)

    $nameLbl = New-Object System.Windows.Forms.Label
    $nameLbl.Text      = $Steps[$i].Label
    $nameLbl.Font      = $FONT_STEP
    $nameLbl.ForeColor = $LGRAY
    $nameLbl.BackColor = $BG2
    $nameLbl.Size      = New-Object System.Drawing.Size(320, 22)
    $nameLbl.Location  = New-Object System.Drawing.Point(76, $y)
    $Panel.Controls.Add($nameLbl)
    $NameLabels += $nameLbl

    $statLbl = New-Object System.Windows.Forms.Label
    $statLbl.Text      = "---"
    $statLbl.Font      = $FONT_STAT
    $statLbl.ForeColor = $GRAY
    $statLbl.BackColor = $BG2
    $statLbl.TextAlign = "MiddleRight"
    $statLbl.Size      = New-Object System.Drawing.Size(88, 22)
    $statLbl.Location  = New-Object System.Drawing.Point(404, $y)
    $Panel.Controls.Add($statLbl)
    $StatusLabels += $statLbl
}

# Barra de progresso
$Progress = New-Object System.Windows.Forms.ProgressBar
$Progress.Minimum   = 0
$Progress.Maximum   = $Steps.Count
$Progress.Value     = 0
$Progress.Style     = "Continuous"
$Progress.Size      = New-Object System.Drawing.Size(500, 14)
$Progress.Location  = New-Object System.Drawing.Point(20, 382)
$Progress.ForeColor = $CYAN
$Form.Controls.Add($Progress)

# Caixa de log
$LogBox = New-Object System.Windows.Forms.RichTextBox
$LogBox.BackColor   = [System.Drawing.Color]::FromArgb(10, 10, 10)
$LogBox.ForeColor   = $GREEN
$LogBox.Font        = $FONT_LOG
$LogBox.Size        = New-Object System.Drawing.Size(500, 110)
$LogBox.Location    = New-Object System.Drawing.Point(20, 404)
$LogBox.ReadOnly    = $true
$LogBox.ScrollBars  = "Vertical"
$LogBox.BorderStyle = "None"
$Form.Controls.Add($LogBox)

function Write-Log($msg) {
    $ts = (Get-Date).ToString("HH:mm:ss")
    $LogBox.AppendText("$ts  $msg`n")
    $LogBox.ScrollToCaret()
    "$ts  $msg" | Out-File -FilePath $LogFile -Append -Encoding UTF8
    [System.Windows.Forms.Application]::DoEvents()
}

# Botoes
$BtnRun = New-Object System.Windows.Forms.Button
$BtnRun.Text      = "EXECUTAR REPARO"
$BtnRun.Font      = $FONT_BTN
$BtnRun.BackColor = $BLUE_BTN
$BtnRun.ForeColor = $WHITE
$BtnRun.FlatStyle = "Flat"
$BtnRun.FlatAppearance.BorderSize = 0
$BtnRun.Size      = New-Object System.Drawing.Size(235, 42)
$BtnRun.Location  = New-Object System.Drawing.Point(20, 528)
$Form.Controls.Add($BtnRun)

$BtnReboot = New-Object System.Windows.Forms.Button
$BtnReboot.Text      = "REINICIAR"
$BtnReboot.Font      = $FONT_BTN
$BtnReboot.BackColor = $RED_BTN
$BtnReboot.ForeColor = $WHITE
$BtnReboot.FlatStyle = "Flat"
$BtnReboot.FlatAppearance.BorderSize = 0
$BtnReboot.Size      = New-Object System.Drawing.Size(150, 42)
$BtnReboot.Location  = New-Object System.Drawing.Point(268, 528)
$BtnReboot.Enabled   = $false
$Form.Controls.Add($BtnReboot)

# Logica do reparo
$BtnRun.Add_Click({
    $BtnRun.Enabled = $false
    $BtnRun.Text    = "Executando..."
    Write-Log "Iniciando reparo de rede..."

    # Backup do registro antes de qualquer alteracao
    Write-Log "Salvando backup do registro..."
    cmd /c "reg export `"HKLM\SYSTEM\CurrentControlSet\Control\Lsa`" `"$BkpDir\lsa.reg`" /y" 2>&1 | Out-Null
    cmd /c "reg export `"HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation`" `"$BkpDir\lanman.reg`" /y" 2>&1 | Out-Null
    Write-Log "Backup salvo em: $BkpDir"
    Write-Log "Log salvo em: $LogFile"

    for ($i = 0; $i -lt $Steps.Count; $i++) {
        $StatusLabels[$i].ForeColor = $YELLOW
        $StatusLabels[$i].Text      = "..."
        [System.Windows.Forms.Application]::DoEvents()

        $hasWarn = $false
        foreach ($cmd in $Steps[$i].Cmds) {
            cmd /c $cmd 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0 -and $i -ne 1) {
                $hasWarn = $true
            }
        }

        if ($hasWarn) {
            $StatusLabels[$i].ForeColor = $YELLOW
            $StatusLabels[$i].Text      = "[AVISO]"
            Write-Log "[$($i+1)/8] $($Steps[$i].Label) - aviso"
        } else {
            $StatusLabels[$i].ForeColor = $GREEN
            $StatusLabels[$i].Text      = "[ OK ]"
            Write-Log "[$($i+1)/8] $($Steps[$i].Label) - OK"
        }

        $Progress.Value = $i + 1
        Start-Sleep -Milliseconds 150
        [System.Windows.Forms.Application]::DoEvents()
    }

    Write-Log "Concluido! Reinicie para aplicar as configuracoes."
    $BtnRun.Text       = "EXECUTAR NOVAMENTE"
    $BtnRun.Enabled    = $true
    $BtnReboot.Enabled = $true
    [System.Windows.Forms.Application]::DoEvents()
})

$BtnReboot.Add_Click({
    cmd /c 'shutdown /r /t 5 /c "Reiniciando - Genius Info"'
    $Form.Close()
})

[void]$Form.ShowDialog()
