<#
.SYNOPSIS
    Windows not activated? Finds out why, and what will actually fix it.

.DESCRIPTION
    Get-ActivationHelp checks how Windows is licensed on this PC and tells you,
    in plain English, which situation you are in and what to do next.

    Typical cases it explains:
      - Windows not activated after a motherboard or hardware change
      - Windows not activated after an update or a reinstall
      - The PC came with Windows Home but Pro is installed (or the other way round)
      - A business (volume / KMS) key is installed on a home PC
      - The product key was used on too many PCs

    It is read-only: it changes nothing, needs no administrator rights and sends
    nothing over the internet. It never shows a full product key.

.PARAMETER AsObject
    Return the findings as an object instead of printing them.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\Get-ActivationHelp.ps1

.NOTES
    Made by 30 Second PC Tips. MIT License.
    Error code meanings follow Microsoft's "Get help with Windows activation errors" page.
    Microsoft and Windows are trademarks of Microsoft. Not affiliated with Microsoft.
#>

[CmdletBinding()]
param(
    [switch]$AsObject
)

$ErrorActionPreference = 'Stop'

# The application ID Windows uses for its own license (Windows 10 and 11).
$windowsAppId = '55c92734-d682-4d71-983e-d6ec3f16059f'

# Last 5 characters of Microsoft's public generic keys. They only choose an edition
# and never activate Windows by themselves. A PC activated by a digital license
# also shows one of these.
$genericKeyEnds = @('8HVX7', 'WXCHW', '6F4BT', '3V66T', 'PKCKT', '2YV77', 'WT2RQ', 'MHBPB', 'QPF8P', '7CFBY', 'DRR8H', '8HV2C')

$editionNames = @{
    'Core'                    = 'Windows Home'
    'CoreN'                   = 'Windows Home N'
    'CoreSingleLanguage'      = 'Windows Home Single Language'
    'CoreCountrySpecific'     = 'Windows Home China'
    'Professional'            = 'Windows Pro'
    'ProfessionalN'           = 'Windows Pro N'
    'ProfessionalWorkstation' = 'Windows Pro for Workstations'
    'ProfessionalEducation'   = 'Windows Pro Education'
    'Education'               = 'Windows Education'
    'Enterprise'              = 'Windows Enterprise'
}

# Short meanings, based on Microsoft's activation error page.
$codeMeaning = @{
    '0xC004F211' = 'The hardware changed and no matching license was found'
    '0xC004F213' = 'No product key was found on this device'
    '0x803F7001' = 'No valid Windows license was found'
    '0xC004F212' = 'The key does not match the installed edition'
    '0xC004F210' = 'The key edition does not match the installed edition'
    '0xC004E016' = 'The key is for a different version or edition'
    '0xC004F034' = 'The key is invalid or for a different version'
    '0xC004F00F' = 'A business (Enterprise) key is used on Home or Pro'
    '0xC004C003' = 'The key is blocked because it was used on too many devices'
    '0xC004C008' = 'The key was used on too many devices'
    '0xC004C770' = 'The key was used on too many devices'
    '0x803FA071' = 'The key was used on too many devices'
    '0xC004C020' = 'The volume license was used on too many devices'
    '0x8007232B' = 'Business (KMS) key: the organization activation server was not found'
    '0xC004F074' = 'Business (KMS) key: no activation server could be reached'
    '0xC004F038' = 'Business (KMS) key: not enough devices on the work network'
    '0x8007007B' = 'Business (KMS) key: the organization activation server was not found'
    '0xC004FC03' = 'No internet, or a firewall is blocking activation'
    '0x8007267C' = 'No internet, or the activation server is unavailable'
    '0x80072F8F' = 'Wrong date or time, or the activation service is unreachable'
    '0xC004E028' = 'Windows is already trying to activate'
    '0xD0000272' = 'The activation server is temporarily unavailable'
    '0xC0000272' = 'The activation server is temporarily unavailable'
    '0xC004C012' = 'The activation server is temporarily unavailable'
    '0xC004C013' = 'The activation server is temporarily unavailable'
    '0xC004C014' = 'The activation server is temporarily unavailable'
    '0x87E10BC6' = 'Activation server or licensing service error'
    '0xC004C060' = 'The key cannot be used, or the servers were busy after an upgrade'
    '0x803FA067' = 'The key cannot be used, or the servers were busy after an upgrade'
    '0xC004F050' = 'The key cannot be used, or the servers were busy after an upgrade'
    '0xC004E003' = 'Other software changed system files'
}

$tooManyCodes = @('0xC004C003', '0xC004C008', '0xC004C770', '0x803FA071', '0xC004C020')
$networkCodes = @('0xC004FC03', '0x8007267C', '0x80072F8F', '0xC004E028', '0xD0000272', '0xC0000272', '0xC004C012', '0xC004C013', '0xC004C014', '0x87E10BC6')
$editionCodes = @('0xC004F212', '0xC004F210', '0xC004E016', '0xC004F034', '0xC004F00F')

function Get-EditionName {
    param([string]$Id)
    if ($Id -and $editionNames.ContainsKey($Id)) { return $editionNames[$Id] }
    if ($Id) { return "Windows $Id" }
    return 'Unknown edition'
}

# ---- Read the facts --------------------------------------------------------

try {
    $editionId = [string](Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -Name EditionID).EditionID
    $filter = "ApplicationID='$windowsAppId' AND PartialProductKey IS NOT NULL"
    $products = @(Get-CimInstance -ClassName SoftwareLicensingProduct -Filter $filter)
    $service = Get-CimInstance -ClassName SoftwareLicensingService
}
catch {
    Write-Host ''
    Write-Host 'Could not read the Windows license information on this PC.' -ForegroundColor Red
    Write-Host 'Try this instead: open Settings > System > Activation and read the message there.'
    Write-Host ''
    exit 1
}

$product = $products | Where-Object { $_.LicenseStatus -eq 1 } | Select-Object -First 1
if (-not $product -and $products.Count -gt 0) { $product = $products[0] }

$installedName = Get-EditionName -Id $editionId
$activated = $false
$keyEnd = ''
$channelText = ''
$errorCode = ''
if ($product) {
    $activated = ([int]$product.LicenseStatus -eq 1)
    $keyEnd = [string]$product.PartialProductKey
    $channelText = ('{0} {1}' -f $product.ProductKeyChannel, $product.Description).ToUpperInvariant()
    $reason = [int64]$product.LicenseStatusReason
    if ($reason -lt 0) { $reason += 4294967296 }
    if (-not $activated -and $reason -ne 0) { $errorCode = '0x{0:X8}' -f $reason }
}

$licenseType = 'Unknown'
if ($channelText -match 'RETAIL') { $licenseType = 'Retail' }
elseif ($channelText -match 'OEM') { $licenseType = 'OEM' }
elseif ($channelText -match 'VOLUME|KMS|MAK|GVLK') { $licenseType = 'Volume' }

$isGeneric = [bool]($keyEnd -and ($genericKeyEnds -contains $keyEnd.ToUpperInvariant()))

# A generic key on the Retail channel means Windows uses (or looks for) a digital license.
if ($isGeneric -and $licenseType -ne 'Volume') { $licenseType = 'Digital license' }

# Only the description of the key stored in the PC's firmware is read, never the key.
$firmwareDesc = [string]$service.OA3xOriginalProductKeyDescription
$firmwareEdition = ''
if ($firmwareDesc -match '\]\s*([A-Za-z]+)') { $firmwareEdition = $Matches[1] }
$firmwareName = $(if ($firmwareEdition) { Get-EditionName -Id $firmwareEdition } else { '' })

# Is a Microsoft account used to sign in? (best guess, read-only)
$usesMicrosoftAccount = $null
try {
    $me = Get-LocalUser -Name $env:USERNAME -ErrorAction Stop
    $usesMicrosoftAccount = ([string]$me.PrincipalSource -eq 'MicrosoftAccount')
}
catch {
    $usesMicrosoftAccount = $null
}

# ---- Work out the situation ------------------------------------------------

$title = ''
$explain = ''
$steps = @()
$activationPage = 'Settings > System > Activation'

if (-not $product) {
    $title = 'No Windows product key is installed.'
    $explain = 'Windows has no key at all, so it cannot activate.'
    $steps = @(
        "Open $activationPage and select Troubleshoot.",
        "If that does not help, enter a product key for $installedName under Change product key."
    )
}
elseif ($activated) {
    $title = 'Windows is activated. Nothing to fix.'
    switch ($licenseType) {
        'Digital license' { $explain = 'Windows is activated by a digital license for this PC''s hardware. Sign in with a Microsoft account so you can reactivate after a hardware change.' }
        'Retail' { $explain = 'Your license is Retail: you can move it to another PC later, one PC at a time.' }
        'OEM' { $explain = 'Your license is OEM: it belongs to this PC.' }
        'Volume' { $explain = 'Your license is a business (volume) license. That is normal on a work or school PC, but not on a home PC.' }
        default { $explain = 'Windows is activated.' }
    }
    $steps = @('Nothing to do.')
}
elseif ($licenseType -eq 'Volume') {
    $title = 'A business (volume) key is installed.'
    $explain = 'Volume keys are made for companies and schools. They activate through the organization''s own server, so a home PC cannot stay activated with one.'
    $steps = @(
        'If this is a work or school PC, connect to the work network or ask your IT team.',
        'If you bought this key for a home PC, ask the seller for a refund or a Retail key.',
        "To activate, enter a Retail or OEM key for $installedName under $activationPage > Change product key."
    )
}
elseif ($networkCodes -contains $errorCode) {
    $title = "Windows could not reach Microsoft's activation servers."
    $explain = "This is usually a connection, date or server problem, not a license problem (error $errorCode)."
    $steps = @(
        'Check your internet connection. Turn off any VPN or extra firewall for a moment.',
        'Check the date and time under Settings > Time & language.',
        "Wait a few hours, then open $activationPage and select Troubleshoot."
    )
}
elseif ($firmwareEdition -and ($firmwareEdition -ne $editionId)) {
    $title = "This PC came with $firmwareName, but $installedName is installed."
    $explain = "The license stored in your PC's firmware only activates $firmwareName."
    $steps = @(
        "To use the free license that came with the PC, reinstall $firmwareName. It activates by itself once you are online.",
        "To keep $installedName, you need a product key for $installedName. Enter it under $activationPage > Change product key."
    )
}
elseif ($firmwareEdition) {
    $title = 'Your PC has its own license, but Windows is not using it.'
    $explain = "The firmware of this PC holds a key for $firmwareName, the same edition you have installed."
    $steps = @(
        "Connect to the internet, open $activationPage and select Troubleshoot.",
        'If that does not work, open PowerShell as administrator and run these two lines:',
        '    slmgr /ipk (Get-CimInstance SoftwareLicensingService).OA3xOriginalProductKey',
        '    slmgr /ato'
    )
}
elseif ($tooManyCodes -contains $errorCode) {
    $title = 'This product key was used on too many PCs.'
    $explain = "Microsoft blocked or limited the key (error $errorCode)."
    $steps = @(
        'If you bought the key, ask the seller for a working key or a refund.',
        'If you moved the key from your old PC after a hardware change, try phone activation: press Windows + R, type slui 4 and press Enter.',
        "Otherwise you need a new key for $installedName."
    )
}
elseif ($isGeneric) {
    $title = "Windows cannot find a license for this PC's hardware."
    $explain = 'No product key of your own is installed, so Windows looks for a digital license. It cannot find one for this hardware. This usually happens after a motherboard change, or after installing a different edition than before.'
    $steps = @(
        "Check that you installed the same edition as before (Home or Pro). This PC has $installedName.",
        'Sign in to Windows with the Microsoft account you used before, as an administrator.',
        "Open $activationPage and select Troubleshoot. If it cannot fix it, choose 'I changed hardware on this device recently', sign in, and pick this PC from the list.",
        "If your PC is not in the list, or the troubleshooter cannot help, the license cannot move to this hardware. This is common for licenses that came with a PC (OEM) or from the old free Windows 7 or 8 upgrade. Then you need a product key for $installedName."
    )
    if ($usesMicrosoftAccount -eq $false) {
        $steps += 'Note: this PC does not seem to use a Microsoft account. Without one, Windows cannot find a digital license linked to you.'
    }
}
elseif ($editionCodes -contains $errorCode) {
    $title = 'Your product key is for a different edition.'
    $explain = "The key does not match $installedName (error $errorCode)."
    $steps = @(
        'Check which edition your key is for (Home or Pro).',
        "Install that edition, or use a key that matches $installedName."
    )
}
else {
    $codePart = $(if ($errorCode) { " (error $errorCode)" } else { '' })
    $title = "Windows did not accept the product key$codePart."
    $explain = 'Your own product key is installed, but it is not activated.'
    $steps = @(
        "Check for typing mistakes and enter the key again under $activationPage > Change product key.",
        "Open $activationPage and select Troubleshoot.",
        'If you changed hardware, try phone activation: press Windows + R, type slui 4 and press Enter.',
        'If the key came from a seller, ask them for help or a replacement.'
    )
}

$meaning = ''
if ($errorCode) {
    if ($codeMeaning.ContainsKey($errorCode)) { $meaning = $codeMeaning[$errorCode] }
    else { $meaning = 'Not on Microsoft''s activation error list. Search the code in Windows Help.' }
}

$result = [pscustomobject]@{
    Edition              = $installedName
    Activated            = $activated
    LicenseType          = $licenseType
    KeyEndsWith          = $keyEnd
    OwnKeyInstalled      = $(if ($product) { -not $isGeneric } else { $false })
    LastError            = $errorCode
    LastErrorMeaning     = $meaning
    FirmwareLicense      = $(if ($firmwareName) { $firmwareName } else { 'None found' })
    UsesMicrosoftAccount = $usesMicrosoftAccount
    Situation            = $title
    Explanation          = $explain
    WhatToDo             = $steps
}

if ($AsObject) {
    return $result
}

# ---- Print -----------------------------------------------------------------

$msText = 'Unknown'
if ($usesMicrosoftAccount -eq $true) { $msText = 'Yes' }
elseif ($usesMicrosoftAccount -eq $false) { $msText = 'No' }

Write-Host ''
Write-Host 'Windows activation help' -ForegroundColor Cyan
Write-Host '-----------------------' -ForegroundColor Cyan
Write-Host ('Windows edition    : ' + $installedName)
Write-Host 'Activated          : ' -NoNewline
if ($activated) { Write-Host 'Yes' -ForegroundColor Green } else { Write-Host 'No' -ForegroundColor Yellow }
Write-Host ('License type       : ' + $licenseType)
Write-Host ('Key ends with      : ' + $(if ($keyEnd) { $keyEnd } else { 'none' }) + $(if ($isGeneric) { ' (generic key, not your own)' } else { '' }))
if ($errorCode) { Write-Host ('Activation error   : ' + $errorCode + ' - ' + $meaning) }
Write-Host ('License in firmware: ' + $result.FirmwareLicense)
Write-Host ('Microsoft account  : ' + $msText)
Write-Host ''
Write-Host 'Your situation' -ForegroundColor Cyan
Write-Host $title -ForegroundColor $(if ($activated) { 'Green' } else { 'Yellow' })
if ($explain) { Write-Host $explain }
Write-Host ''
Write-Host 'What to do' -ForegroundColor Cyan
$n = 1
foreach ($s in $steps) {
    if ($s.StartsWith('    ')) { Write-Host $s -ForegroundColor White }
    else { Write-Host ("{0}. {1}" -f $n, $s); $n++ }
}
Write-Host ''
