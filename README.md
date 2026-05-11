# Backup Automático de Favoritos

Script PowerShell para backup automático de favoritos dos navegadores (Chrome, Edge, Firefox) sem necessidade de permissões administrativas.

## O Problema

Quando você opta por não sincronizar favoritos do navegador para manter separação entre ambiente pessoal e profissional, todos os seus links ficam armazenados localmente no PC. Isso significa:

- ❌ Formatou o PC? Perdeu tudo
- ❌ Trocou de máquina? Perdeu tudo  
- ❌ Problema técnico? Perdeu tudo

Em ambientes corporativos com políticas restritivas (Task Scheduler bloqueado, sem permissões de admin), as soluções tradicionais de backup simplesmente não funcionam.

## A Solução

Script que configura backup automático usando a **pasta Inicializar do Windows** (`shell:startup`), executando silenciosamente a cada login sem precisar de privilégios administrativos.

### Funcionalidades

✅ Backup de Chrome, Edge e/ou Firefox (selecionável)  
✅ Escolha do local de salvamento (padrão: Documentos\BACKUP_FAVORITOS)  
✅ Execução automática ao ligar o PC (opcional)  
✅ Backup timestamped (mantém histórico dos últimos 30 dias)  
✅ Execução silenciosa em background  
✅ Não requer permissões administrativas  
✅ Não depende de Task Scheduler ou ferramentas bloqueadas

## Como Usar

### 1. Download

Baixe o arquivo `setup_backup_favoritos.ps1`

### 2. Executar

Clique com botão direito no arquivo > **Executar com PowerShell**

### 3. Configuração Interativa

O script vai guiar você por 3 etapas:

**Etapa 1: Escolha os navegadores**
```
[1] Google Chrome
[2] Microsoft Edge  
[3] Mozilla Firefox
[4] Todos os navegadores
```

**Etapa 2: Local de salvamento**
- Pressione Enter para usar o padrão: `Documentos\BACKUP_FAVORITOS`
- Ou digite um caminho personalizado

**Etapa 3: Execução automática**
```
[1] Executar apenas agora
[2] Executar automaticamente ao ligar o PC
```

### 4. Pronto!

O script cria:
- `runner.ps1` - Script de backup
- `runner_silent.vbs` - Executor invisível (se escolheu execução automática)
- Atalho na pasta Inicializar (se escolheu execução automática)

## Estrutura de Arquivos Gerados

```
📁 BACKUP_FAVORITOS/
├── runner.ps1                          # Script principal de backup
├── runner_silent.vbs                   # Executor invisível
├── Chrome_Bookmarks_latest.json        # Backup mais recente (Chrome)
├── Chrome_Bookmarks_20260511_093045.json
├── Edge_Bookmarks_latest.json          # Backup mais recente (Edge)
├── Edge_Bookmarks_20260511_093045.json
└── ...
```

## Como Restaurar Favoritos

### Chrome / Edge
1. Abra o navegador
2. `Configurações` > `Favoritos` > `Importar favoritos e configurações`
3. Escolha o arquivo `.json` do backup

### Firefox  
1. Abra o Firefox
2. `Favoritos` > `Gerenciar favoritos` > `Importar e fazer backup` > `Restaurar` > `Escolher arquivo`
3. Selecione o arquivo `.sqlite` do backup

## Execução Manual

Para executar o backup manualmente a qualquer momento:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\Users\SEU_USUARIO\Documents\BACKUP_FAVORITOS\runner.ps1"
```

Ou simplesmente clique duas vezes no arquivo `runner.ps1`

## Desativar Execução Automática

1. Pressione `Win + R`
2. Digite `shell:startup`
3. Apague o atalho "Backup Favoritos"

## Requisitos

- Windows 10/11
- PowerShell 5.1 ou superior (já vem instalado no Windows)
- Navegadores: Chrome, Edge e/ou Firefox

## Funcionamento Técnico

1. **Detecção de navegadores**: Busca arquivos de favoritos nos caminhos padrão
   - Chrome: `%LOCALAPPDATA%\Google\Chrome\User Data\Default\Bookmarks`
   - Edge: `%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Bookmarks`
   - Firefox: `%APPDATA%\Mozilla\Firefox\Profiles\*.default*\places.sqlite`

2. **Backup timestamped**: Cria cópias com data/hora no nome do arquivo

3. **Manutenção automática**: Remove backups com mais de 30 dias (mantém `*_latest.*`)

4. **Execução silenciosa**: Usa arquivo `.vbs` para executar PowerShell em background sem janelas visíveis

## Por Que Não Usa Task Scheduler?

Ambientes corporativos frequentemente bloqueiam:
- Criação de tarefas agendadas (mesmo sem admin)
- Execução de `schtasks.exe`
- Cmdlets do PowerShell como `Register-ScheduledTask`

A pasta **Inicializar** é acessível para qualquer usuário e não requer permissões especiais.

## Segurança

- ✅ Código 100% open source e auditável
- ✅ Não conecta com internet
- ✅ Não envia dados para lugar nenhum
- ✅ Apenas copia arquivos locais para pasta local
- ✅ Não modifica favoritos originais

## Contribuindo

Contribuições são bem-vindas! Sinta-se livre para:
- Reportar bugs
- Sugerir melhorias
- Enviar pull requests

## Licença

MIT License - use livremente

