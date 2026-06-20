param (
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

    $version = ""
    $available = $false

    if ($tool -eq "node") {
        $result = node --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            $version = $result.Trim()
            $available = $true
        }
    } elseif ($tool -eq "npm") {
        $result = npm --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            $version = $result.Trim()
            $available = $true
        } else {
            Write-Output "npm check failed. Attempting Set-ExecutionPolicy..."
            Set-ExecutionPolicy RemoteSigned -Scope CurrentUser 2>&1 | Out-Null
            $result = npm --version 2>$null
            if ($LASTEXITCODE -eq 0 -and $result) {
                $version = $result.Trim()
                $available = $true
            }
        }
    } elseif ($tool -eq "php") {
        $result = php --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            $firstLine = ($result -split "`n")[0]
            if ($firstLine -match "PHP\s+([\d\.]+)") {
                $version = $matches[1]
            } else {
                $version = $firstLine.Trim()
            }
            $available = $true
        }
    } elseif ($tool -eq "python") {
        $result = python --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            $version = $result.Trim()
            $available = $true
        } else {
            $result = python3 --version 2>$null
            if ($LASTEXITCODE -eq 0 -and $result) {
                $version = $result.Trim()
                $available = $true
            }
        }
    } elseif ($tool -eq "uv") {
        $result = uv --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            $version = $result.Trim()
            $available = $true
        }
    } elseif ($tool -eq "composer") {
        $result = composer --version 2>$null
        if ($LASTEXITCODE -eq 0 -and $result) {
            if ($result -match "Composer\s+version\s+([\d\.]+)") {
                $version = $matches[1]
            } else {
                $version = $result.Trim()
            }
            $available = $true
        }
    }

    if ($available) {
        Write-Output "[PASS] $tool is available. Version: $version"
        $passCount++
    } else {
        Write-Output "[FAIL] $tool is not available."
        $failCount++
        if ($Install) {
            Write-Output "Installing $tool..."
            if ($tool -eq "node") {
                Write-Output "Downloading and installing Node.js..."
                $installer = "https://nodejs.org/dist/v20.12.2/node-v20.12.2-x64.msi"
                $outPath = "$env:TEMP\node-installer.msi"
                try {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri $installer -OutFile $outPath
                    Write-Output "Running Node.js installer..."
                    Start-Process msiexec.exe -ArgumentList "/i `"$outPath`" /quiet /norestart" -Wait
                    Write-Output "Node.js installation completed."
                } catch {
                    Write-Output "Node.js installation failed: $_"
                }
            } elseif ($tool -eq "npm") {
                Write-Output "npm is bundled with Node.js. Please install Node.js first."
            } elseif ($tool -eq "php") {
                Write-Output "Downloading and installing PHP..."
                $phpZip = "https://windows.php.net/downloads/releases/php-8.3.6-nts-Win32-vs16-x64.zip"
                $zipPath = "$env:TEMP\php.zip"
                $extractPath = "C:\php"
                try {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri $phpZip -OutFile $zipPath
                    Expand-Archive -Path $zipPath -DestinationPath $extractPath -Force
                    $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
                    if ($currentPath -notlike "*C:\php*") {
                        [Environment]::SetEnvironmentVariable("Path", "$currentPath;C:\php", "User")
                    }
                    Write-Output "PHP installation completed."
                } catch {
                    Write-Output "PHP installation failed: $_"
                }
            } elseif ($tool -eq "python") {
                Write-Output "Downloading and installing Python..."
                $installer = "https://www.python.org/ftp/python/3.12.3/python-3.12.3-amd64.exe"
                $outPath = "$env:TEMP\python-installer.exe"
                try {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri $installer -OutFile $outPath
                    Write-Output "Running Python installer..."
                    Start-Process $outPath -ArgumentList "/quiet InstallAllUsers=1 PrependPath=1" -Wait
                    Write-Output "Python installation completed."
                } catch {
                    Write-Output "Python installation failed: $_"
                }
            } elseif ($tool -eq "uv") {
                Write-Output "Installing uv via official script..."
                try {
                    $scriptPath = "$env:TEMP\uv-install.ps1"
                    Invoke-WebRequest -Uri "https://astral.sh/uv/install.ps1" -OutFile $scriptPath
                    & $scriptPath
                    Write-Output "uv installation completed."
                } catch {
                    Write-Output "uv installation failed: $_"
                }
            } elseif ($tool -eq "composer") {
                Write-Output "Downloading and installing Composer..."
                $setupPath = "$env:TEMP\composer-setup.php"
                $composerPath = "C:\ProgramData\ComposerSetup\composer.phar"
                try {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri "https://getcomposer.org/installer" -OutFile $setupPath
                    php $setupPath --install-dir="C:\ProgramData\ComposerSetup" --filename=composer.phar
                    Write-Output "Composer installation completed."
                } catch {
                    Write-Output "Composer installation failed: $_"
                }
            }
        }
    }
}

Write-Output ""
Write-Output "======================================="
Write-Output "| Check complete. Passed: $passCount, Failed: $failCount"
Write-Output "======================================="
