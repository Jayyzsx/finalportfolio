<#
.SYNOPSIS
  Stores the Supabase Transaction Pooler connection string in User Secrets.

.DESCRIPTION
  Prompts for the pooler host, the exact pooler user name and the database password
  (the password prompt is masked), then writes
  ConnectionStrings:DefaultConnection to the User Secrets of portfolio/portfolio.csproj.
  Nothing is written to appsettings.json and nothing is committed to Git.
  Run it from the repository root (the folder that contains the "portfolio" folder).
#>
$ErrorActionPreference = 'Stop'

$project = Join-Path $PSScriptRoot '..\portfolio\portfolio.csproj'
if (-not (Test-Path $project)) {
    throw "Cannot find $project. Run this script from the repository that contains the 'portfolio' folder."
}

$poolerHost = (Read-Host 'Transaction Pooler host (for example aws-0-region.pooler.supabase.com)').Trim()
$poolerUser = (Read-Host 'Pooler user name, copied exactly from Supabase (for example postgres.projectref)').Trim()
$securePassword = Read-Host 'Database password' -AsSecureString

if (-not $poolerHost -or -not $poolerUser) { throw 'The host and the user name are both required.' }
if ($poolerHost -match '[;=\s]' -or $poolerUser -match '[;=\s]') {
    throw 'The host and the user name must not contain spaces, ";" or "=".'
}

$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
try {
    $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}
if ([string]::IsNullOrEmpty($password)) { throw 'The password is required.' }

# Quote the password so characters such as ";" or "=" cannot break the connection string.
$quotedPassword = '"' + $password.Replace('"', '""') + '"'
$connection = "Host=$poolerHost;Port=6543;Database=postgres;Username=$poolerUser;Password=$quotedPassword;SSL Mode=Require"

dotnet user-secrets set 'ConnectionStrings:DefaultConnection' $connection --project $project | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'dotnet user-secrets failed.' }

Write-Host 'Saved ConnectionStrings:DefaultConnection to User Secrets (password not shown).'
Write-Host 'Next: set Editor:Username, Editor:Password and the Supabase:* secrets (see SETUP.md, steps 3 and 4).'
