# Checks this tenant's settings against the intended baseline.
# Read-only. Nothing is changed.
# Requires: az login

$pass = 0; $fail = 0

function Check($name, $actual, $expected) {
    if ("$actual" -eq "$expected") {
        Write-Host "PASS  $name" -ForegroundColor Green
        $script:pass++
    } else {
        Write-Host "FAIL  $name" -ForegroundColor Red
        Write-Host "      expected: $expected"
        Write-Host "      actual:   $actual"
        $script:fail++
    }
}

Write-Host "`n--- Automated checks ---`n"

$policy = az rest --method GET `
    --url "https://graph.microsoft.com/v1.0/policies/authorizationPolicy" |
    ConvertFrom-Json

# Only admins and designated inviters may invite guests
Check "Guest invites restricted" $policy.allowInvitesFrom "adminsAndGuestInviters"

# Guests get the most restricted level of directory access
Check "Guest access restricted" $policy.guestUserRoleId "2af84b1e-32c8-42b7-82bc-daa82404023b"

# Ordinary users should not be able to create new tenants
Check "Users cannot create tenants" $policy.defaultUserRolePermissions.allowedToCreateTenants $false

# Ordinary users should not be able to register applications
Check "Users cannot create apps" $policy.defaultUserRolePermissions.allowedToCreateApps $false

Write-Host "`n--- Manual checks (not readable with this sign-in) ---`n"
Write-Host "Admin consent workflow   expected: On"
Write-Host "  Entra admin center > Enterprise apps > Consent and permissions"
Write-Host "Security defaults        expected: Enabled"
Write-Host "  Entra admin center > Overview > Properties"
Write-Host "SMS sign-in              expected: Disabled"
Write-Host "Voice call sign-in       expected: Disabled"
Write-Host "  Entra admin center > Authentication methods > Policies"

Write-Host "`nPassed: $pass   Failed: $fail`n"