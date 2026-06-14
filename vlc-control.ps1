# vlc-control.ps1
# Control flotante para VLC via su interfaz HTTP
# Firma: Luisdlahuerta

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# ====== CONFIGURACION ======
$vlcHost = "127.0.0.1"
$vlcPort = 8080
$vlcPass = "vlcremoto"   # debe coincidir con la contrasena puesta en VLC
# ============================

$base = "http://${vlcHost}:${vlcPort}/requests"
$cred = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$vlcPass"))
$headers = @{ Authorization = "Basic $cred" }

function Send-VlcCommand($comando) {
    try {
        $url = "$base/status.xml"
        if ($comando) { $url += "?$comando" }
        $resp = Invoke-RestMethod -Uri $url -Headers $headers -TimeoutSec 2
        return $resp
    } catch {
        return $null
    }
}

# ====== INTERFAZ XAML ======
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="VLC Control" Height="60" Width="380"
        WindowStyle="None" AllowsTransparency="True" Background="#E6202020"
        Topmost="True" ShowInTaskbar="False" ResizeMode="NoResize">
    <Border CornerRadius="10" Background="#E6202020" BorderBrush="#555555" BorderThickness="1">
        <Grid x:Name="mainGrid" Margin="6">
            <Grid.RowDefinitions>
                <RowDefinition Height="18"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>

            <!-- Display con scroll del titulo y boton de cerrar -->
            <Grid Grid.Row="0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <Border Grid.Column="0" Background="#1A1A1A" CornerRadius="3" ClipToBounds="True" Margin="0,0,4,0">
                    <Canvas x:Name="scrollCanvas" Height="16">
                        <TextBlock x:Name="txtTitulo" Text="Sin reproduccion"
                                   Foreground="#00FF99" FontFamily="Consolas" FontSize="10"
                                   Canvas.Left="5" Canvas.Top="0"/>
                    </Canvas>
                </Border>
                <Button x:Name="btnCerrar" Grid.Column="1" Content="X" FontSize="10" FontWeight="Bold"
                        Foreground="White" Background="#CC0000" BorderThickness="0"
                        Width="18" Height="16" ToolTip="Cerrar widget"/>
            </Grid>

            <!-- Controles -->
            <Grid Grid.Row="1" Margin="0,4,0,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="2*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>

                <Button x:Name="btnPrev" Grid.Column="0" Content="|&lt;&lt;" FontSize="11" FontWeight="Bold" Margin="2" ToolTip="Pista anterior"/>
                <Button x:Name="btnRew" Grid.Column="1" Content="&lt;&lt;" FontSize="12" FontWeight="Bold" Margin="2" ToolTip="Retroceder 10s"/>
                <Button x:Name="btnPlay" Grid.Column="2" Content="Pausa" FontSize="10" FontWeight="Bold" Margin="2" ToolTip="Reproducir / Pausar"/>
                <Button x:Name="btnFwd" Grid.Column="3" Content="&gt;&gt;" FontSize="12" FontWeight="Bold" Margin="2" ToolTip="Avanzar 10s"/>
                <Button x:Name="btnNext" Grid.Column="4" Content="&gt;&gt;|" FontSize="11" FontWeight="Bold" Margin="2" ToolTip="Pista siguiente"/>

                <Slider x:Name="sliderVol" Grid.Column="5" Minimum="0" Maximum="100" Value="50"
                        VerticalAlignment="Center" Margin="6,0,6,0" ToolTip="Volumen"/>

                <Button x:Name="btnGiro" Grid.Column="6" Content="Giro" FontSize="9" FontWeight="Bold" Margin="2" ToolTip="Poner en vertical / horizontal" Width="32"/>
            </Grid>
        </Grid>
    </Border>
</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

$txtTitulo   = $window.FindName("txtTitulo")
$scrollCanvas= $window.FindName("scrollCanvas")
$btnPrev     = $window.FindName("btnPrev")
$btnRew      = $window.FindName("btnRew")
$btnPlay     = $window.FindName("btnPlay")
$btnFwd      = $window.FindName("btnFwd")
$btnNext     = $window.FindName("btnNext")
$sliderVol   = $window.FindName("sliderVol")
$btnGiro     = $window.FindName("btnGiro")
$btnCerrar   = $window.FindName("btnCerrar")
$mainGrid    = $window.FindName("mainGrid")

# Posicion inicial: pegado al borde derecho, encima de la barra de tareas
$window.Left = [System.Windows.SystemParameters]::WorkArea.Width - $window.Width - 10
$window.Top  = [System.Windows.SystemParameters]::WorkArea.Height - $window.Height - 10

# Mover ventana arrastrando (excepto sobre los controles)
$window.Add_MouseLeftButtonDown({
    param($s,$e)
    $window.DragMove()
})

# ====== LOGICA DE BOTONES ======
$btnPlay.Add_Click({ Send-VlcCommand "command=pl_pause" })
$btnNext.Add_Click({ Send-VlcCommand "command=pl_next" })
$btnPrev.Add_Click({ Send-VlcCommand "command=pl_previous" })
$btnFwd.Add_Click({ Send-VlcCommand "command=seek&val=+10" })
$btnRew.Add_Click({ Send-VlcCommand "command=seek&val=-10" })

$sliderActualizando = $false
$sliderVol.Add_ValueChanged({
    if (-not $sliderActualizando) {
        $volReal = [math]::Round($sliderVol.Value * 5.12)  # VLC usa 0-512
        Send-VlcCommand "command=volume&val=$volReal"
    }
})

# ====== MODO VERTICAL / HORIZONTAL ======
$global:vertical = $false
$btnGiro.Add_Click({
    if (-not $global:vertical) {
        # Pasar a vertical
        $window.Width = 60
        $window.Height = 380
        $mainGrid.LayoutTransform = New-Object System.Windows.Media.RotateTransform(90)
        $global:vertical = $true
    } else {
        # Volver a horizontal
        $window.Width = 380
        $window.Height = 60
        $mainGrid.LayoutTransform = $null
        $global:vertical = $false
    }
    $window.Left = [System.Windows.SystemParameters]::WorkArea.Width - $window.Width - 10
    $window.Top  = [System.Windows.SystemParameters]::WorkArea.Height - $window.Height - 10
})

# Cerrar con clic derecho o con el boton X
$window.Add_MouseRightButtonDown({ $window.Close() })
$btnCerrar.Add_Click({ $window.Close() })

# ====== TIMER: actualizar estado, titulo (scroll) y volumen ======
$global:scrollOffset = 0
$global:ultimoTitulo = ""

$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(400)

$timer.Add_Tick({
    $estado = Send-VlcCommand ""
    if ($estado -eq $null) {
        $txtTitulo.Text = "VLC no detectado (ver README)"
        return
    }

    # Titulo de la pista actual
    $info = $estado.root.information.category | Where-Object { $_.name -eq "meta" }
    $titulo = $null
    if ($info) {
        $titulo = ($info.info | Where-Object { $_.name -eq "title" }).'#text'
        if (-not $titulo) {
            $titulo = ($info.info | Where-Object { $_.name -eq "filename" }).'#text'
        }
    }
    if (-not $titulo) { $titulo = "Sin reproduccion" }

    if ($titulo -ne $global:ultimoTitulo) {
        $txtTitulo.Text = "  $titulo  "
        $global:scrollOffset = 0
        $global:ultimoTitulo = $titulo
    }

    # Efecto scroll horizontal del titulo
    $ancho = $txtTitulo.ActualWidth
    $canvasAncho = $scrollCanvas.ActualWidth
    if ($ancho -gt $canvasAncho -and $canvasAncho -gt 0) {
        $global:scrollOffset -= 2
        if ($global:scrollOffset -lt -$ancho) { $global:scrollOffset = $canvasAncho }
        [System.Windows.Controls.Canvas]::SetLeft($txtTitulo, $global:scrollOffset)
    } else {
        [System.Windows.Controls.Canvas]::SetLeft($txtTitulo, 5)
    }

    # Volumen actual (sincronizar slider sin disparar evento)
    $vol = [int]$estado.root.volume
    if ($vol -ge 0) {
        $global:sliderActualizando = $true
        $sliderVol.Value = [math]::Round($vol / 5.12)
        $global:sliderActualizando = $false
    }

    # Texto play/pausa
    $estadoTexto = $estado.root.state
    if ($estadoTexto -eq "playing") {
        $btnPlay.Content = "Pausa"
    } else {
        $btnPlay.Content = "Play"
    }
})

$timer.Start()
$window.ShowDialog() | Out-Null
