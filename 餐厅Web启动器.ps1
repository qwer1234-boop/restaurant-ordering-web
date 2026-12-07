$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $PSCommandPath
$WebRoot = Join-Path $Root 'restaurant-web'
$JavaHome = 'C:\Program Files\Zulu\zulu-21'
$JavaExe = Join-Path $JavaHome 'bin\java.exe'
$Jar = Join-Path $Root 'restaurant-java\target\restaurant-java-1.0.0.jar'
$MysqlExe = 'C:\Users\syxlw\mysql\mysql-8.4.3-winx64\bin\mysqld.exe'
$MyIni = 'C:/Users/syxlw/mysql/my.ini'
$WebUrl = 'http://localhost:5500'

function Test-Port([int]$Port, [int]$TimeoutMs = 700) {
  $client = New-Object System.Net.Sockets.TcpClient
  try {
    $ar = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
    if (-not $ar.AsyncWaitHandle.WaitOne($TimeoutMs)) { return $false }
    $client.EndConnect($ar)
    return $true
  } catch { return $false } finally { $client.Close() }
}

function Wait-Port([int]$Port, [int]$TimeoutMs = 20000) {
  $deadline = (Get-Date).AddMilliseconds($TimeoutMs)
  while ((Get-Date) -lt $deadline) {
    if (Test-Port $Port) { return $true }
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Milliseconds 500
  }
  return $false
}

function Wait-Health([int]$TimeoutMs = 45000) {
  $deadline = (Get-Date).AddMilliseconds($TimeoutMs)
  while ((Get-Date) -lt $deadline) {
    try {
      $r = Invoke-RestMethod 'http://127.0.0.1:8080/api/health' -TimeoutSec 2
      if ($r.code -eq 0) { return $true }
    } catch { }
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Milliseconds 800
  }
  return $false
}

$form = New-Object System.Windows.Forms.Form
$form.Text = '餐厅 Web 启动器'
$form.Size = New-Object System.Drawing.Size(520, 330)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(247, 244, 239)
$form.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 10)

$title = New-Object System.Windows.Forms.Label
$title.Text = '🍜 美味餐厅 · Web 启动器'
$title.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 17, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(29, 33, 41)
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(28, 24)
$form.Controls.Add($title)

$desc = New-Object System.Windows.Forms.Label
$desc.Text = '自动检查 MySQL → 启动后端 → 启动网页 → 打开浏览器'
$desc.ForeColor = [System.Drawing.Color]::FromArgb(134, 144, 156)
$desc.AutoSize = $true
$desc.Location = New-Object System.Drawing.Point(30, 66)
$form.Controls.Add($desc)

$status = New-Object System.Windows.Forms.Label
$status.Text = '等待启动'
$status.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 11, [System.Drawing.FontStyle]::Bold)
$status.ForeColor = [System.Drawing.Color]::FromArgb(255, 107, 53)
$status.AutoSize = $true
$status.Location = New-Object System.Drawing.Point(30, 108)
$form.Controls.Add($status)

$hint = New-Object System.Windows.Forms.Label
$hint.Text = '首次启动会等后端约 10–30 秒；依赖已装好。'
$hint.ForeColor = [System.Drawing.Color]::FromArgb(134, 144, 156)
$hint.AutoSize = $true
$hint.Location = New-Object System.Drawing.Point(30, 138)
$form.Controls.Add($hint)

$startBtn = New-Object System.Windows.Forms.Button
$startBtn.Text = '一键启动'
$startBtn.Size = New-Object System.Drawing.Size(140, 48)
$startBtn.Location = New-Object System.Drawing.Point(30, 188)
$startBtn.BackColor = [System.Drawing.Color]::FromArgb(255, 107, 53)
$startBtn.ForeColor = [System.Drawing.Color]::White
$startBtn.FlatStyle = 'Flat'
$startBtn.FlatAppearance.BorderSize = 0
$form.Controls.Add($startBtn)

$openBtn = New-Object System.Windows.Forms.Button
$openBtn.Text = '打开网页'
$openBtn.Size = New-Object System.Drawing.Size(120, 48)
$openBtn.Location = New-Object System.Drawing.Point(185, 188)
$openBtn.BackColor = [System.Drawing.Color]::White
$openBtn.FlatStyle = 'Flat'
$openBtn.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(229, 230, 235)
$form.Controls.Add($openBtn)

$exitBtn = New-Object System.Windows.Forms.Button
$exitBtn.Text = '退出'
$exitBtn.Size = New-Object System.Drawing.Size(80, 48)
$exitBtn.Location = New-Object System.Drawing.Point(320, 188)
$exitBtn.BackColor = [System.Drawing.Color]::FromArgb(29, 33, 41)
$exitBtn.ForeColor = [System.Drawing.Color]::White
$exitBtn.FlatStyle = 'Flat'
$exitBtn.FlatAppearance.BorderSize = 0
$form.Controls.Add($exitBtn)

$footer = New-Object System.Windows.Forms.Label
$footer.Text = '关闭此窗口不会停止服务；需要时在任务管理器结束 java/python/mysqld。'
$footer.ForeColor = [System.Drawing.Color]::FromArgb(160, 166, 177)
$footer.AutoSize = $true
$footer.Location = New-Object System.Drawing.Point(30, 258)
$form.Controls.Add($footer)

$script:startedPids = @()

function Set-Status([string]$text) {
  $status.Text = $text
  [System.Windows.Forms.Application]::DoEvents()
}

function Start-All {
  $startBtn.Enabled = $false
  try {
    Set-Status '1/3 检查 MySQL 3307...'
    if (-not (Test-Port 3307)) {
      if (-not (Test-Path $MysqlExe)) { throw "找不到 MySQL：$MysqlExe" }
      $p = Start-Process -FilePath $MysqlExe -ArgumentList "--defaults-file=`"$MyIni`"", '--console' -WindowStyle Minimized -PassThru
      $script:startedPids += $p.Id
      if (-not (Wait-Port 3307 20000)) { throw 'MySQL 启动超时，请检查 3307 是否被占用' }
    }
    Set-Status '2/3 启动后端 8080...'
    if (-not (Test-Port 8080)) {
      if (-not (Test-Path $Jar)) { throw "找不到后端 jar：$Jar`n请先在 restaurant-java 执行 mvn package" }
      if (-not (Test-Path $JavaExe)) { throw "找不到 Java：$JavaExe" }
      $p = Start-Process -FilePath $JavaExe -ArgumentList '-jar', $Jar -WorkingDirectory (Split-Path $Jar) -WindowStyle Minimized -PassThru
      $script:startedPids += $p.Id
      if (-not (Wait-Health 45000)) { throw '后端启动超时，请查看 Java 窗口/日志' }
    }
    Set-Status '3/3 启动网页 5500...'
    if (-not (Test-Port 5500)) {
      $python = (Get-Command python.exe -ErrorAction SilentlyContinue).Source
      if (-not $python) { throw '找不到 python.exe，无法启动静态网页' }
      $p = Start-Process -FilePath $python -ArgumentList '-m', 'http.server', '5500' -WorkingDirectory $WebRoot -WindowStyle Minimized -PassThru
      $script:startedPids += $p.Id
      if (-not (Wait-Port 5500 10000)) { throw '网页服务启动超时，5500 可能被占用' }
    }
    Set-Status '启动完成，正在打开浏览器...'
    Start-Process $WebUrl
    Set-Status '✓ 已启动：http://localhost:5500'
  } catch {
    Set-Status '✗ 启动失败'
    [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, '启动失败', 'OK', 'Error') | Out-Null
  } finally {
    $startBtn.Enabled = $true
  }
}

$startBtn.Add_Click({ Start-All })
$openBtn.Add_Click({ Start-Process $WebUrl })
$exitBtn.Add_Click({ $form.Close() })

$iconPath = Join-Path $WebRoot 'assets\restaurant.ico'
if (Test-Path $iconPath) {
  try { $form.Icon = New-Object System.Drawing.Icon($iconPath) } catch { }
}

[void]$form.ShowDialog()
