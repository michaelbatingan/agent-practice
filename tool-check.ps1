param(
    [switch]$Install
)

$tools = @("node", "npm", "php", "python", "uv", "composer")
$passCount = 0
$failCount = 0

Write-Output "======================================="
Write-Output "| Tool Check Script"
Write-Output "======================================="
Write-Output ""

foreach ($tool in $tools) {
    Write-Output "---------------------------------------"
    Write-Output "Checking $tool..."

    $available = $false
    $versionOutput = ""

    if ($tool -eq "node") {
        $versionOutput = & node --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true }
    } elseif ($tool -eq "npm") {
        $versionOutput = & npm --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true }
    } elseif ($tool -eq "php") {
        $versionOutput = & php --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true; $versionOutput = ($versionOutput | Select-Object -First 1) }
    } elseif ($tool -eq "python") {
        $versionOutput = & python --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true }
    } elseif ($tool -eq "uv") {
        $versionOutput = & uv --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true }
    } elseif ($tool -eq "composer") {
        $versionOutput = & composer --version 2>&1
        if ($LASTEXITCODE -eq 0) { $available = $true }
    }

    if ($available) {
        $passCount++
        Write-Output "[PASS] $tool is available. Version: $versionOutput"
    } else {
        $failCount++
        Write-Output "$tool is not available."
        Write-Output "$versionOutput"

        if ($tool -eq "npm") {
            Write-Output "Attempting to set execution policy to allow script execution..."
            Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
            Write-Output "Execution policy updated. Restart PowerShell and try again."
        }

        if ($Install) {
            Write-Output "Installing $tool..."

            if ($tool -eq "node") {
                winget install OpenJS.NodeJS.LTS
            } elseif ($tool -eq "npm") {
                Write-Output "npm is bundled with Node.js. Install Node.js first."
            } elseif ($tool -eq "php") {
                winget install PHP.PHP
            } elseif ($tool -eq "python") {
                winget install Python.Python
            } elseif ($tool -eq "uv") {
                winget install astral.uv
            } elseif ($tool -eq "composer") {
                winget install Composer.Composer
            }
        }
    }

    Write-Output ""
}

Write-Output "======================================="
Write-Output "| Check complete. Passed: $passCount, Failed: $failCount"
Write-Output "======================================="
