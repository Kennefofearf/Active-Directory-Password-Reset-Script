Import-Module ActiveDirectory

clear

Write-Output "Password Reset Tool"

Write-Output ""

$pw1 = @("Yellow", "Green", "Purple", "Brown", "Lavender", "Easy", "Fast", "Large", "Exciting", "Pretty", "Orange", "Sweet", "Beautiful")

$pw2 = "-"

$pw3 = @("january", "february", "august", "september", "october", "november", "december", "buffalo", "apple", "pear", "bicycle", "airplane", "elephant")

$pw4 = @(1000..2025)

$username = ""

$name = ""

while ($name -eq "") {

$username = Read-Host -Prompt "Please enter a username"

Write-Host "Searching for $username..."

Write-Host ""

try {

$name = Get-ADUser -Identity $username -Properties *

Write-Host $name

$isLocked = $name.LockedOut

$isDisabled = $name.Enabled

$isExpired = $name.AccountExpirationDate

    try {

$manager = Get-ADUser -Identity $name.manager -Properties *

$managerName = $manager.DisplayName

$managerEmail = $manager.mail

$fullManager = "$managerName / $managerEmail"

    } catch {

        $fullManager = "No manager listed"

    }

Write-Host "Account is locked: $isLocked"

Write-Host "Account is enabled: $isDisabled"

if ($isExpired -eq $null) {

    Write-Host "Account is expired: Account does not expire."

    } elseif ($isExpired -lt (Get-Date)) {

    Write-Host "Account is expired: True / $isExpired"

    } else {

    Write-Host "Account is expired: False / $isExpired"

    }

Write-Host "Manager: $fullManager"

} catch {

Write-Host "No user found..."

    }

}

if ($isLocked) {

Write-Host ""

Write-Host "Unlock this user's account?"

$unlockPrompt = Read-Host -Prompt "(y) to unlock, any other key to skip."

    if ($unlockPrompt -eq "y") {

        try {

        Unlock-ADAccount -Identity $username

        Write-Host "Unlocked"

        } catch {

        Write-Host "Failed to unlock the account..."

        }

    } else {

    Write-Host "Skipping..."

    }

}

Write-Host ""

$pwPrompt = "Set a new password for $username ?"

Write-Output $pwPrompt

$pwConfirmation = Read-Host -Prompt "(y) to reset, any other key to skip."

if ($pwConfirmation -eq "y") {

    while ($newpw.Length -lt 16) {

    $newpw = ""

    $rand1 = ""

    $rand2 = ""

    $rand1 = $pw1 | Get-Random

    $rand2 = $pw3 | Get-Random

    $rand3 = $pw4 | Get-Random

    $newpw = $rand1 + $pw2 + $rand2 + $rand3

    $securepw = ConvertTo-SecureString $newpw -AsPlainText -Force

    }

    try {

    Set-ADAccountPassword -Identity $username -NewPassword $securepw -Reset

    Write-Host ""

    Write-Host "The password was reset to: " -NoNewline

    Write-Host "$newpw" -ForegroundColor White -BackgroundColor Black

    } catch {

    Write-Error "Password reset failed."

    }

    } elseif ($pwConfirmation -ne "y") {

    Write-Host "Skipping..."

    }

Write-Host ""

Write-Host "Would you like to enable a password reset on the user's next login?"

$resetOnLogin = Read-Host -Prompt "(y) to enable, any other key to exit."

if ($resetOnLogin -eq "y"){

    Set-ADUser $username -ChangePasswordAtLogon $true

    Write-Host "Enabled"

    Write-Host "Exiting..."

} elseif ($resetOnLogin -ne "y") {

    Write-Host "Exiting..."

}

Remove-Variable * -ErrorAction SilentlyContinue; $error.Clear();

clear