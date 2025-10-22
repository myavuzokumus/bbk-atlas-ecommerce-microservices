# GitHub First Push Script
# Atlas E-commerce projesini GitHub'a ilk kez yüklemek için

Write-Host "🚀 Atlas E-commerce - GitHub First Push" -ForegroundColor Blue
Write-Host "========================================" -ForegroundColor Blue
Write-Host ""

# 1. Git durumunu kontrol et
Write-Host "📋 Step 1: Checking Git status..." -ForegroundColor Yellow
if (Test-Path .git) {
    Write-Host "✅ Git repository already initialized" -ForegroundColor Green
} else {
    Write-Host "⚠️  Git repository not found. Initializing..." -ForegroundColor Yellow
    git init
    Write-Host "✅ Git repository initialized" -ForegroundColor Green
}
Write-Host ""

# 2. .env dosyasını kontrol et
Write-Host "📋 Step 2: Checking .env file..." -ForegroundColor Yellow
if (Test-Path .env) {
    Write-Host "✅ .env file exists" -ForegroundColor Green
    Write-Host "⚠️  Make sure .env contains NO real tokens!" -ForegroundColor Yellow
    Write-Host "   Real tokens should be in GitHub Secrets, not in .env" -ForegroundColor Yellow
    
    $continue = Read-Host "   Have you checked .env for real tokens? (y/n)"
    if ($continue -ne "y") {
        Write-Host "❌ Please check .env file first!" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "⚠️  .env file not found. Creating from .env.example..." -ForegroundColor Yellow
    Copy-Item .env.example .env
    Write-Host "✅ .env file created" -ForegroundColor Green
}
Write-Host ""

# 3. .gitignore'u kontrol et
Write-Host "📋 Step 3: Checking .gitignore..." -ForegroundColor Yellow
if (Test-Path .gitignore) {
    $gitignoreContent = Get-Content .gitignore -Raw
    if ($gitignoreContent -match "\.env") {
        Write-Host "✅ .env is in .gitignore" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Adding .env to .gitignore..." -ForegroundColor Yellow
        Add-Content .gitignore "`n.env"
        Write-Host "✅ .env added to .gitignore" -ForegroundColor Green
    }
} else {
    Write-Host "❌ .gitignore not found!" -ForegroundColor Red
    exit 1
}
Write-Host ""

# 4. Git status göster
Write-Host "📋 Step 4: Git status..." -ForegroundColor Yellow
git status
Write-Host ""

# 5. İlk commit
Write-Host "📋 Step 5: Creating initial commit..." -ForegroundColor Yellow
$createCommit = Read-Host "Create initial commit? (y/n)"
if ($createCommit -eq "y") {
    git add .
    
    Write-Host "Files to be committed:" -ForegroundColor Cyan
    git status --short
    Write-Host ""
    
    $confirmCommit = Read-Host "Confirm commit? (y/n)"
    if ($confirmCommit -eq "y") {
        git commit -m "feat: initial project setup with microservices architecture

    - Microservices architecture (User, Catalog, Payment services)
    - GraphQL API Gateway
    - Docker Compose orchestration
    - Traefik load balancer
    - Couchbase database with bucket separation
    - RabbitMQ message queue
    - VictoriaMetrics + Grafana monitoring
    - Cloudflare integration
    - GitHub Actions CI/CD
    - Comprehensive documentation"
        
        Write-Host "✅ Initial commit created" -ForegroundColor Green
    } else {
        Write-Host "❌ Commit cancelled" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "⚠️  Skipping commit" -ForegroundColor Yellow
}
Write-Host ""

# 6. GitHub repository bilgisi al
Write-Host "📋 Step 6: GitHub repository setup..." -ForegroundColor Yellow
Write-Host "Please create a repository on GitHub:" -ForegroundColor Cyan
Write-Host "  1. Go to: https://github.com/new" -ForegroundColor Cyan
Write-Host "  2. Repository name: bbk-atlas-ecommerce-microservices" -ForegroundColor Cyan
Write-Host "  3. Description: Modern microservices architecture for Atlas E-commerce" -ForegroundColor Cyan
Write-Host "  4. Visibility: Public (or Private)" -ForegroundColor Cyan
Write-Host "  5. DO NOT add README, .gitignore, or license" -ForegroundColor Cyan
Write-Host "  6. Click 'Create repository'" -ForegroundColor Cyan
Write-Host ""

$repoCreated = Read-Host "Have you created the repository on GitHub? (y/n)"
if ($repoCreated -ne "y") {
    Write-Host "❌ Please create the repository first!" -ForegroundColor Red
    exit 1
}
Write-Host ""

# 7. Remote ekle
Write-Host "📋 Step 7: Adding remote..." -ForegroundColor Yellow
$username = Read-Host "Enter your GitHub username"
$repoName = Read-Host "Enter repository name (default: bbk-atlas-ecommerce-microservices)"
if ([string]::IsNullOrWhiteSpace($repoName)) {
    $repoName = "bbk-atlas-ecommerce-microservices"
}

$remoteUrl = "https://github.com/$username/$repoName.git"
Write-Host "Remote URL: $remoteUrl" -ForegroundColor Cyan

# Check if remote already exists
$existingRemote = git remote get-url origin 2>$null
if ($existingRemote) {
    Write-Host "⚠️  Remote 'origin' already exists: $existingRemote" -ForegroundColor Yellow
    $updateRemote = Read-Host "Update remote URL? (y/n)"
    if ($updateRemote -eq "y") {
        git remote set-url origin $remoteUrl
        Write-Host "✅ Remote URL updated" -ForegroundColor Green
    }
} else {
    git remote add origin $remoteUrl
    Write-Host "✅ Remote added" -ForegroundColor Green
}
Write-Host ""

# 8. Main branch'i push et
Write-Host "📋 Step 8: Pushing to main branch..." -ForegroundColor Yellow
$pushMain = Read-Host "Push to main branch? (y/n)"
if ($pushMain -eq "y") {
    git branch -M main
    git push -u origin main
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Successfully pushed to main branch" -ForegroundColor Green
    } else {
        Write-Host "❌ Push failed! Check your credentials and try again." -ForegroundColor Red
        Write-Host "   You may need to configure Git credentials:" -ForegroundColor Yellow
        Write-Host "   git config --global user.name 'Your Name'" -ForegroundColor Yellow
        Write-Host "   git config --global user.email 'your-email@example.com'" -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "⚠️  Skipping push to main" -ForegroundColor Yellow
}
Write-Host ""

# 9. Develop branch oluştur
Write-Host "📋 Step 9: Creating develop branch..." -ForegroundColor Yellow
$createDevelop = Read-Host "Create and push develop branch? (y/n)"
if ($createDevelop -eq "y") {
    git checkout -b develop
    git push -u origin develop
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Successfully created and pushed develop branch" -ForegroundColor Green
    } else {
        Write-Host "❌ Push failed!" -ForegroundColor Red
        exit 1
    }
    
    # Main'e geri dön
    git checkout main
    Write-Host "✅ Switched back to main branch" -ForegroundColor Green
} else {
    Write-Host "⚠️  Skipping develop branch" -ForegroundColor Yellow
}
Write-Host ""

# 10. Özet
Write-Host "========================================" -ForegroundColor Blue
Write-Host "🎉 GitHub Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Blue
Write-Host ""
Write-Host "📊 Summary:" -ForegroundColor Cyan
Write-Host "  ✅ Git repository initialized" -ForegroundColor Green
Write-Host "  ✅ Initial commit created" -ForegroundColor Green
Write-Host "  ✅ Remote added: $remoteUrl" -ForegroundColor Green
Write-Host "  ✅ Main branch pushed" -ForegroundColor Green
if ($createDevelop -eq "y") {
    Write-Host "  ✅ Develop branch created and pushed" -ForegroundColor Green
}
Write-Host ""
Write-Host "🔗 Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Visit: https://github.com/$username/$repoName" -ForegroundColor Yellow
Write-Host "  2. Add GitHub Secrets (Settings → Secrets and variables → Actions)" -ForegroundColor Yellow
Write-Host "     - CLOUDFLARE_TUNNEL_TOKEN" -ForegroundColor Yellow
Write-Host "     - GRAFANA_ADMIN_PASSWORD" -ForegroundColor Yellow
Write-Host "  3. Add Repository Variables" -ForegroundColor Yellow
Write-Host "     - ENABLE_AUTO_DEPLOY: false" -ForegroundColor Yellow
Write-Host "  4. Check GitHub Actions (Actions tab)" -ForegroundColor Yellow
Write-Host ""
Write-Host "📚 Documentation:" -ForegroundColor Cyan
Write-Host "  - GitHub Setup: docs/github-setup-guide.md" -ForegroundColor Yellow
Write-Host "  - Deployment: docs/local-deployment-workflow.md" -ForegroundColor Yellow
Write-Host "  - Demo Cheat Sheet: docs/demo-cheat-sheet.md" -ForegroundColor Yellow
Write-Host ""
Write-Host "🚀 Happy coding!" -ForegroundColor Green
