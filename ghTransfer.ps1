param([string]$Message = '', [switch]$Preview)
$ErrorActionPreference = 'Stop'
$destination = 'https://github.com/vivaciousdove/api-qa-portfolio.git'

function Git-Run([string[]]$Arguments) {
    & git @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Git stopped: git $($Arguments -join ' ')" }
}
function Git-Read([string[]]$Arguments) {
    $value = & git @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Git stopped: git $($Arguments -join ' ')" }
    return ($value -join "`n").Trim()
}

try {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git must be installed.' }
    Write-Host "Project: $PSScriptRoot"
    Write-Host "Destination: $destination"
    if (-not (Test-Path -LiteralPath "$PSScriptRoot\collections\regression.postman_collection.json")) {
        throw 'Keep both transfer scripts in the portfolio project folder.'
    }
    if ($Preview) {
        Write-Host 'Preview passed. No changes made. Normal execution reviews, commits, and pushes project changes.'
        exit 0
    }
    Push-Location -LiteralPath $PSScriptRoot
    try {
        # First use: connect this existing folder without replacing its files.
        if (-not (Test-Path -LiteralPath '.git')) { Git-Run @('init', '-b', 'main') }
        $top = Git-Read @('rev-parse', '--show-toplevel')
        if ([IO.Path]::GetFullPath($top).TrimEnd('\','/') -ine $PSScriptRoot.TrimEnd('\','/')) {
            throw 'This folder is inside another Git repository. Stopping.'
        }
        $remotes = @(& git remote)
        if ('origin' -notin $remotes) { Git-Run @('remote', 'add', 'origin', $destination) }
        $remote = Git-Read @('remote', 'get-url', 'origin')
        $pushRemote = Git-Read @('remote', 'get-url', '--push', 'origin')
        if ($remote -ne $destination -or $pushRemote -ne $destination) {
            throw 'The configured destination is different from the expected portfolio repository.'
        }
        Write-Host 'Checking GitHub history. Git may ask you to sign in.'
        Git-Run @('fetch', 'origin')
        # A new local repository has no HEAD commit yet. --quiet makes this
        # expected condition return an exit code without a PowerShell error.
        & git rev-parse --verify --quiet HEAD > $null
        if ($LASTEXITCODE -ne 0) {
            Git-Run @('remote', 'set-head', 'origin', '-a')
            $default = Git-Read @('symbolic-ref', '--short', 'refs/remotes/origin/HEAD')
            # Mixed reset sets the starting history/index, preserving local files.
            Git-Run @('reset', '--mixed', $default)
            Git-Run @('branch', '-M', ($default -replace '^origin/', ''))
        }
        $branch = Git-Read @('branch', '--show-current')
        if (-not $branch) { throw 'No working branch is selected.' }
        $counts = (Git-Read @('rev-list', '--left-right', '--count', "HEAD...origin/$branch")) -split '\s+'
        if ([int]$counts[1] -gt 0) {
            throw 'GitHub has newer commits. Sync those changes first; ask for help if needed. No automatic merge was attempted.'
        }
        Write-Host "`nChanges to transfer:"
        Git-Run @('status', '--short')
        $changes = Git-Read @('status', '--porcelain')
        if (-not $changes -and [int]$counts[0] -eq 0) {
            Write-Host 'Everything is already up to date.'
            exit 0
        }
        Write-Host 'Includes saved edits, new files, and deletions. Git ignore rules exclude node_modules/ and reports/.'
        if ((Read-Host 'Commit and push these changes? Type Y to continue') -ine 'Y') {
            Write-Host 'Cancelled. Nothing committed or pushed.'
            exit 0
        }
        if ($changes) {
            $name = Git-Read @('config', 'user.name')
            $email = Git-Read @('config', 'user.email')
            if (-not $name -or -not $email) { throw 'Set your Git commit name and email before transferring.' }
            if (-not $Message.Trim()) {
                $Message = Read-Host 'Commit message (Enter for Update API QA portfolio)'
                if (-not $Message.Trim()) { $Message = 'Update API QA portfolio' }
            }
            Git-Run @('add', '--all', '--', '.')
            Git-Run @('commit', '-m', $Message)
        }
        # A normal push rejects conflicting remote changes. Never force-push.
        Git-Run @('push', '--set-upstream', 'origin', $branch)
        Write-Host 'Pushed successfully. Watch the test workflow:'
        Write-Host 'https://github.com/vivaciousdove/api-qa-portfolio/actions'
    }
    finally { Pop-Location }
    exit 0
}
catch {
    Write-Host "Transfer stopped: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'If a commit succeeded before a push failed, it remains saved locally.'
    exit 1
}
