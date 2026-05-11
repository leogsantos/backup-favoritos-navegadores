# setup_backup_favoritos.ps1
# Script de configuração única para backup automático de favoritos

# Configura encoding para UTF-8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$Host.UI.RawUI.WindowTitle = "Configuração de Backup de Favoritos"
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "   BACKUP AUTOMÁTICO DE FAVORITOS" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# ETAPA 1: Seleção de navegadores
Write-Host "Selecione os navegadores para backup:" -ForegroundColor Yellow
Write-Host "  [1] Google Chrome"
Write-Host "  [2] Microsoft Edge"
Write-Host "  [3] Mozilla Firefox"
Write-Host "  [4] Todos os navegadores"
Write-Host ""
$escolhaBrowser = Read-Host "Digite sua escolha (1-4)"

$navegadores = @()
switch ($escolhaBrowser) {
    "1" { $navegadores = @("Chrome") }
    "2" { $navegadores = @("Edge") }
    "3" { $navegadores = @("Firefox") }
    "4" { $navegadores = @("Chrome", "Edge", "Firefox") }
    default { 
        Write-Host "Opção inválida. Usando todos os navegadores." -ForegroundColor Red
        $navegadores = @("Chrome", "Edge", "Firefox")
    }
}

Write-Host ""
Write-Host "Navegadores selecionados: $($navegadores -join ', ')" -ForegroundColor Green
Write-Host ""

# ETAPA 2: Seleção do destino
Write-Host "Escolha o local de salvamento:" -ForegroundColor Yellow
Write-Host "  [Enter] Usar padrão: Documentos\BACKUP_FAVORITOS"
Write-Host "  [Caminho] Digitar caminho personalizado"
Write-Host ""
$caminhoEscolhido = Read-Host "Digite o caminho ou pressione Enter para padrão"

if ([string]::IsNullOrWhiteSpace($caminhoEscolhido)) {
    $destinoBackup = Join-Path -Path ([Environment]::GetFolderPath("MyDocuments")) -ChildPath "BACKUP_FAVORITOS"
} else {
    $destinoBackup = $caminhoEscolhido
}

# Cria pasta de destino se não existir
if (-not (Test-Path $destinoBackup)) {
    New-Item -ItemType Directory -Path $destinoBackup -Force | Out-Null
}

Write-Host ""
Write-Host "Destino configurado: $destinoBackup" -ForegroundColor Green
Write-Host ""

# ETAPA 3: Agendamento
Write-Host "Configurar execução automática?" -ForegroundColor Yellow
Write-Host "  [1] Executar apenas agora"
Write-Host "  [2] Executar automaticamente ao ligar o PC"
Write-Host ""
$escolhaAgendamento = Read-Host "Digite sua escolha (1-2)"

$configurarAgendamento = ($escolhaAgendamento -eq "2")

# GERAR SCRIPT RUNNER
$navegadoresFormatados = $navegadores | ForEach-Object { "`"$_`"" }
$navegadoresString = $navegadoresFormatados -join ', '

$scriptRunner = @"
# runner.ps1
# Script gerado automaticamente - NÃO EDITAR MANUALMENTE

`$destinoBackup = "$destinoBackup"
`$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

# Caminhos dos navegadores
`$caminhos = @{
    "Chrome" = Join-Path `$env:LOCALAPPDATA "Google\Chrome\User Data\Default\Bookmarks"
    "Edge" = Join-Path `$env:LOCALAPPDATA "Microsoft\Edge\User Data\Default\Bookmarks"
    "Firefox" = Join-Path `$env:APPDATA "Mozilla\Firefox\Profiles"
}

# Navegadores configurados
`$navegadoresSelecionados = @($navegadoresString)

foreach (`$nav in `$navegadoresSelecionados) {
    if (`$nav -eq "Firefox") {
        # Firefox usa estrutura diferente (places.sqlite)
        `$profilePath = `$caminhos["Firefox"]
        if (Test-Path `$profilePath) {
            `$profiles = Get-ChildItem -Path `$profilePath -Filter "*.default*" -Directory
            foreach (`$profile in `$profiles) {
                `$placesFile = Join-Path `$profile.FullName "places.sqlite"
                if (Test-Path `$placesFile) {
                    `$destinoArquivo = Join-Path `$destinoBackup "Firefox_places_`$timestamp.sqlite"
                    Copy-Item -Path `$placesFile -Destination `$destinoArquivo -Force
                    
                    `$latest = Join-Path `$destinoBackup "Firefox_places_latest.sqlite"
                    Copy-Item -Path `$placesFile -Destination `$latest -Force
                }
            }
        }
    } else {
        # Chrome e Edge usam formato JSON
        `$origem = `$caminhos[`$nav]
        if (Test-Path `$origem) {
            `$destinoArquivo = Join-Path `$destinoBackup "`${nav}_Bookmarks_`$timestamp.json"
            Copy-Item -Path `$origem -Destination `$destinoArquivo -Force
            
            `$latest = Join-Path `$destinoBackup "`${nav}_Bookmarks_latest.json"
            Copy-Item -Path `$origem -Destination `$latest -Force
        }
    }
}

# Limpeza de backups antigos (mantém últimos 30 dias)
`$dataLimite = (Get-Date).AddDays(-30)
Get-ChildItem -Path `$destinoBackup -File | Where-Object { 
    `$_.Name -notlike "*_latest.*" -and `$_.LastWriteTime -lt `$dataLimite 
} | Remove-Item -Force

"@

$caminhoRunner = Join-Path -Path $destinoBackup -ChildPath "runner.ps1"
$scriptRunner | Out-File -FilePath $caminhoRunner -Encoding UTF8 -Force

Write-Host "Script runner.ps1 criado em: $caminhoRunner" -ForegroundColor Green
Write-Host ""

# EXECUTAR AGORA
Write-Host "Executando backup inicial..." -ForegroundColor Cyan
& powershell.exe -ExecutionPolicy Bypass -File $caminhoRunner
Write-Host ""

# CONFIGURAR INICIALIZAÇÃO AUTOMÁTICA
if ($configurarAgendamento) {
    Write-Host "Configurando execução automática na inicialização..." -ForegroundColor Cyan
    
    # Caminho da pasta de inicialização do usuário
    $startupFolder = [Environment]::GetFolderPath("Startup")
    
    # Cria VBS invisível para executar o PowerShell sem janela
    $vbsContent = @"
Set WshShell = CreateObject("WScript.Shell")
WshShell.Run "powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File ""$caminhoRunner""", 0, False
"@
    
    $vbsPath = Join-Path -Path $destinoBackup -ChildPath "runner_silent.vbs"
    $vbsContent | Out-File -FilePath $vbsPath -Encoding ASCII -Force
    
    # Cria atalho na pasta de inicialização
    $shortcutPath = Join-Path -Path $startupFolder -ChildPath "Backup Favoritos.lnk"
    
    $WshShell = New-Object -ComObject WScript.Shell
    $Shortcut = $WshShell.CreateShortcut($shortcutPath)
    $Shortcut.TargetPath = "wscript.exe"
    $Shortcut.Arguments = "`"$vbsPath`""
    $Shortcut.WorkingDirectory = $destinoBackup
    $Shortcut.WindowStyle = 7  # Minimizado
    $Shortcut.Description = "Backup automático de favoritos dos navegadores"
    $Shortcut.Save()
    
    Write-Host ""
    Write-Host "Execução automática configurada com sucesso!" -ForegroundColor Green
    Write-Host "  O backup será executado automaticamente ao ligar o PC" -ForegroundColor Gray
    Write-Host "  Atalho criado em: Inicializar > Backup Favoritos" -ForegroundColor Gray
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "         CONFIGURAÇÃO CONCLUÍDA" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Resumo:" -ForegroundColor Yellow
Write-Host "  Navegadores: $($navegadores -join ', ')"
Write-Host "  Destino: $destinoBackup"
if ($configurarAgendamento) {
    Write-Host "  Execução automática: Ativada (ao ligar o PC)"
} else {
    Write-Host "  Execução automática: Não configurada"
}
Write-Host ""
Write-Host "Para executar manualmente a qualquer momento:" -ForegroundColor Yellow
Write-Host "  Clique duas vezes em: $caminhoRunner" -ForegroundColor White
Write-Host ""

if ($configurarAgendamento) {
    Write-Host "Para desativar execução automática:" -ForegroundColor Cyan
    Write-Host "  Apague o atalho em: shell:startup" -ForegroundColor Gray
    Write-Host ""
}

Pause