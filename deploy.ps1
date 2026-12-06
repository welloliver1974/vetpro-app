# Deploy script for vetpro-app (Windows PowerShell)
# ---------------------------------------------------
# 1. Atualiza o código-fonte a partir do repositório remoto
# 2. Remove caches gerados pelo Next.js/Turbopack
# 3. Reinstala dependências (usando legacy-peer-deps para evitar conflitos)
# 4. Compila a aplicação para produção
# 5. Reinicia o processo da aplicação (exemplo usando PM2 ou serviço do Windows)
# ---------------------------------------------------

# Configurações
$repoDir = "E:\Apps\vetpro-app"
$serviceName = "vetpro-app"   # nome do serviço ou processo que roda a aplicação

# Função auxiliar para imprimir etapas
function Log-Info($msg) {
    Write-Host "[INFO] $msg" -ForegroundColor Cyan
}

Log-Info "Iniciando deploy..."

# Entrar no diretório do projeto
Set-Location -Path $repoDir

# 1. Atualizar código
Log-Info "Fazendo git pull..."
git fetch origin
if ($LASTEXITCODE -ne 0) { throw "Falha ao buscar alterações do remoto" }

git reset --hard origin/master
if ($LASTEXITCODE -ne 0) { throw "Falha ao resetar branch local" }

# 2. Limpar caches
Log-Info "Removendo caches (node_modules, .next, .turbo)..."
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue .\node_modules
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue .\ .next
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue .\ .turbo

# 3. Instalar dependências
Log-Info "Instalando dependências (npm install --legacy-peer-deps)..."
npm install --legacy-peer-deps
if ($LASTEXITCODE -ne 0) { throw "npm install falhou" }

# 4. Build da aplicação
Log-Info "Executando build (npm run build)..."
npm run build
if ($LASTEXITCODE -ne 0) { throw "Build falhou" }

# 5. Reiniciar serviço
# Caso use PM2 (gerenciador de processos Node.js)
if (Get-Command pm2 -ErrorAction SilentlyContinue) {
    Log-Info "Reiniciando processo com PM2..."
    pm2 restart $serviceName
    if ($LASTEXITCODE -ne 0) { throw "PM2 restart falhou" }
} else {
    # Caso use um serviço do Windows (ex.: nssm, sc)
    Log-Info "Reiniciando serviço Windows (se existir)..."
    try {
        Restart-Service -Name $serviceName -Force -ErrorAction Stop
    } catch {
        Log-Info "Serviço '$serviceName' não encontrado ou falha ao reiniciar. Verifique manualmente."
    }
}

Log-Info "Deploy concluído com sucesso!"
