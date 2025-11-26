Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$global:ModemList = @()

# ----- Form -----
$form = New-Object System.Windows.Forms.Form
$form.Text = "Modem AT Command Tool (Multi-port)"
$form.StartPosition = "CenterScreen"
$form.ClientSize = New-Object System.Drawing.Size(780, 420)
$form.BackColor = [System.Drawing.Color]::FromArgb(30,30,30)
$form.ForeColor = [System.Drawing.Color]::White

# ----- Label -----
$labelList = New-Object System.Windows.Forms.Label
$labelList.Text = "Detected Modem Ports (Win32_POTSModem):"
$labelList.AutoSize = $true
$labelList.Location = New-Object System.Drawing.Point(20, 20)
$form.Controls.Add($labelList)

# ----- ListBox (multi select) -----
$listPorts = New-Object System.Windows.Forms.ListBox
$listPorts.Location = New-Object System.Drawing.Point(20, 45)
$listPorts.Size = New-Object System.Drawing.Size(300, 200)
$listPorts.BackColor = [System.Drawing.Color]::FromArgb(45,45,48)
$listPorts.ForeColor = [System.Drawing.Color]::White
$listPorts.SelectionMode = "MultiExtended"
$form.Controls.Add($listPorts)

# ----- Status label -----
$statusLabel = New-Object System.Windows.Forms.Label
$statusLabel.AutoSize = $true
$statusLabel.Location = New-Object System.Drawing.Point(20, 255)
$statusLabel.ForeColor = [System.Drawing.Color]::LightGray
$form.Controls.Add($statusLabel)

# ----- Buttons: Refresh / Close / Select All -----
$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Text = "Refresh"
$btnRefresh.Location = New-Object System.Drawing.Point(20, 290)
$btnRefresh.Size = New-Object System.Drawing.Size(100, 30)
$btnRefresh.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnRefresh.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($btnRefresh)

$btnClose = New-Object System.Windows.Forms.Button
$btnClose.Text = "Close"
$btnClose.Location = New-Object System.Drawing.Point(140, 290)
$btnClose.Size = New-Object System.Drawing.Size(100, 30)
$btnClose.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnClose.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($btnClose)

$btnSelectAll = New-Object System.Windows.Forms.Button
$btnSelectAll.Text = "Select All"
$btnSelectAll.Location = New-Object System.Drawing.Point(260, 290)
$btnSelectAll.Size = New-Object System.Drawing.Size(80, 30)
$btnSelectAll.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnSelectAll.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($btnSelectAll)

# ----- AT Command Group -----
$grpAt = New-Object System.Windows.Forms.GroupBox
$grpAt.Text = "AT Command (broadcast to all selected modems)"
$grpAt.Location = New-Object System.Drawing.Point(350, 20)
$grpAt.Size = New-Object System.Drawing.Size(400, 350)
$form.Controls.Add($grpAt)

$lblSelected = New-Object System.Windows.Forms.Label
$lblSelected.Text = "Selected modems: 0"
$lblSelected.AutoSize = $true
$lblSelected.Location = New-Object System.Drawing.Point(15, 25)
$grpAt.Controls.Add($lblSelected)

$lblCmd = New-Object System.Windows.Forms.Label
$lblCmd.Text = "AT command:"
$lblCmd.AutoSize = $true
$lblCmd.Location = New-Object System.Drawing.Point(15, 55)
$grpAt.Controls.Add($lblCmd)

$txtCmd = New-Object System.Windows.Forms.TextBox
$txtCmd.Location = New-Object System.Drawing.Point(15, 75)
$txtCmd.Size = New-Object System.Drawing.Size(200, 23)
$txtCmd.BackColor = [System.Drawing.Color]::FromArgb(45,45,48)
$txtCmd.ForeColor = [System.Drawing.Color]::White
$grpAt.Controls.Add($txtCmd)

$btnSend = New-Object System.Windows.Forms.Button
$btnSend.Text = "Send"
$btnSend.Location = New-Object System.Drawing.Point(225, 73)
$btnSend.Size = New-Object System.Drawing.Size(60, 26)
$btnSend.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnSend.ForeColor = [System.Drawing.Color]::White
$grpAt.Controls.Add($btnSend)

# CFUN preset buttons
$btnCFUN0 = New-Object System.Windows.Forms.Button
$btnCFUN0.Text = "CFUN=0"
$btnCFUN0.Location = New-Object System.Drawing.Point(295, 73)
$btnCFUN0.Size = New-Object System.Drawing.Size(70, 26)
$btnCFUN0.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnCFUN0.ForeColor = [System.Drawing.Color]::White
$grpAt.Controls.Add($btnCFUN0)

$btnCFUN1 = New-Object System.Windows.Forms.Button
$btnCFUN1.Text = "CFUN=1"
$btnCFUN1.Location = New-Object System.Drawing.Point(295, 105)
$btnCFUN1.Size = New-Object System.Drawing.Size(70, 26)
$btnCFUN1.BackColor = [System.Drawing.Color]::FromArgb(70,70,70)
$btnCFUN1.ForeColor = [System.Drawing.Color]::White
$grpAt.Controls.Add($btnCFUN1)

$lblLog = New-Object System.Windows.Forms.Label
$lblLog.Text = "Log:"
$lblLog.AutoSize = $true
$lblLog.Location = New-Object System.Drawing.Point(15, 110)
$grpAt.Controls.Add($lblLog)

$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Location = New-Object System.Drawing.Point(15, 130)
$txtLog.Size = New-Object System.Drawing.Size(360, 200)
$txtLog.Multiline = $true
$txtLog.ReadOnly = $true
$txtLog.ScrollBars = "Vertical"
$txtLog.BackColor = [System.Drawing.Color]::FromArgb(45,45,48)
$txtLog.ForeColor = [System.Drawing.Color]::White
$grpAt.Controls.Add($txtLog)

$grpAt.Enabled = $false

# ----- Helper functions -----
function Add-Log {
    param([string]$Message)
    $time = Get-Date -Format "HH:mm:ss"
    $txtLog.AppendText("$time  $Message`r`n")
}

function Update-SelectedCount {
    $count = $listPorts.SelectedIndices.Count
    $lblSelected.Text = "Selected modems: $count"
}

function Detect-ModemPorts {
    $listPorts.Items.Clear()
    $txtLog.Clear()
    $txtCmd.Clear()
    $global:ModemList = @()
    $lblSelected.Text = "Selected modems: 0"
    $statusLabel.Text = ""
    $grpAt.Enabled = $false

    try {
        $modems = Get-CimInstance Win32_POTSModem -ErrorAction Stop
    }
    catch {
        $modems = Get-WmiObject Win32_POTSModem -ErrorAction SilentlyContinue
    }

    if (-not $modems) {
        $listPorts.Items.Add("No modem ports found (Win32_POTSModem empty)")
        $statusLabel.Text = "$(Get-Date -Format 'HH:mm:ss') - No modem ports found"
        return
    }

    # Only modems attached to COM ports
    $modems = $modems | Where-Object { $_.AttachedTo -match "^COM\d+" }

    if (-not $modems -or $modems.Count -eq 0) {
        $listPorts.Items.Add("No modem ports with COM attached")
        $statusLabel.Text = "$(Get-Date -Format 'HH:mm:ss') - No modem COM ports found"
        return
    }

    foreach ($m in $modems) {
        $display = "$($m.Name) ($($m.AttachedTo))"
        $listPorts.Items.Add($display)
        $global:ModemList += $m
    }

    $statusLabel.Text = "$(Get-Date -Format 'HH:mm:ss') - $($modems.Count) modem port(s) detected"
    $grpAt.Enabled = $true
}

function Send-ATCommand {
    param(
        [string]$Command
    )

    $selectedIndices = $listPorts.SelectedIndices
    if ($selectedIndices.Count -eq 0) {
        Add-Log "No modem selected"
        return
    }

    $cmd = $Command.Trim()
    if ($cmd -eq "") {
        Add-Log "No command to send"
        return
    }

    # Command with CRLF
    $send = $cmd + "`r`n"

    foreach ($idx in $selectedIndices) {
        if ($idx -lt 0 -or $idx -ge $global:ModemList.Count) { continue }

        $modem = $global:ModemList[$idx]
        $portName = $modem.AttachedTo

        try {
            $sp = New-Object System.IO.Ports.SerialPort $portName, 115200, "None", 8, "One"
            $sp.Handshake = "None"
            $sp.ReadTimeout = 1000
            $sp.WriteTimeout = 1000
            $sp.DtrEnable = $true
            $sp.RtsEnable = $true
            $sp.NewLine = "`r`n"

            $sp.Open()

            Add-Log "TX ${portName}: $cmd"

            $sp.DiscardInBuffer()
            $sp.Write($send)

            # Read response up to ~2s
            $builder = New-Object System.Text.StringBuilder
            $sw = [System.Diagnostics.Stopwatch]::StartNew()

            while ($sw.ElapsedMilliseconds -lt 2000) {
                try {
                    $chunk = $sp.ReadExisting()
                    if ($chunk -and $chunk.Length -gt 0) {
                        [void]$builder.Append($chunk)
                    }
                } catch {
                    # ignore read timeout issues
                }
                Start-Sleep -Milliseconds 100
            }

            $resp = $builder.ToString()

            if ($resp) {
                $respLines = $resp -replace "`r`n", "`n" -split "`n"
                foreach ($line in $respLines) {
                    if ($line.Trim() -ne "") {
                        Add-Log "RX ${portName}: $line"
                    }
                }
            }
            else {
                Add-Log "RX ${portName}: (no data)"
            }

            $sp.Close()
        }
        catch {
            Add-Log "Error on ${portName}: $($_.Exception.Message)"
        }
    }
}

# ----- Events -----
$btnRefresh.Add_Click({ Detect-ModemPorts })
$btnClose.Add_Click({ $form.Close() })

$btnSelectAll.Add_Click({
    for ($i = 0; $i -lt $listPorts.Items.Count; $i++) {
        $listPorts.SetSelected($i, $true)
    }
    Update-SelectedCount
})

$listPorts.Add_SelectedIndexChanged({ Update-SelectedCount })

# generic Send button (uses textbox)
$btnSend.Add_Click({
    Send-ATCommand $txtCmd.Text
})

# CFUN preset buttons
$btnCFUN0.Add_Click({
    Send-ATCommand "AT+CFUN=0"
})

$btnCFUN1.Add_Click({
    Send-ATCommand "AT+CFUN=1"
})

$form.Add_Shown({ Detect-ModemPorts })

[System.Windows.Forms.Application]::EnableVisualStyles()
[System.Windows.Forms.Application]::Run($form)
