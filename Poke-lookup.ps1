param(
    [Parameter(Position = 0)]
    [string]$Query #CPU uses as text input
)

function Format-StatLabel {
    param ([string]$StatName)

    if ($StatName -eq "hp") {
        return "HP"
    }

    $words = ($StatName -split "-") | ForEach-Object {
        if ($_.Length -gt 0) {
            $_.Substring(0, 1).ToUpper() + $_.Substring(1)
        }
    }
    return ($words -join " ")
}

function Show-Panels {
    param (
        [string[]]$LeftLines,
        [string[]]$RightLines,
        [int]$PanelWidth = 34,
        [string]$Title = ""
    )

    $innerWidth = $PanelWidth - 4
    $totalWidth = ($PanelWidth * 2) + 2
    $maxRows = [math]::Max($LeftLines.Count, $RightLines.Count)
    $border = "+" + ("-" * ($PanelWidth - 2)) + "+"

    Write-Output ""

    if (-not [string]::IsNullOrWhiteSpace($Title)) {
        $trimmedTitle = $Title.Trim()
        if ($trimmedTitle.Length -gt $totalWidth) {
            $trimmedTitle = $trimmedTitle.Substring(0, $totalWidth)
        }
        $leftPad = [math]::Floor(($totalWidth - $trimmedTitle.Length) / 2)
        $rightPad = $totalWidth - $trimmedTitle.Length - $leftPad
        Write-Output ((" " * $leftPad) + $trimmedTitle + (" " * $rightPad))
    }

    Write-Output "$border  $border"

    for($i = 0; $i -lt $maxRows; $i++) {
        $leftRaw = if ($i -lt $LeftLines.Count) { $LeftLines[$i] } else { "" }
        $rightRaw = if ($i -lt $RightLines.Count) { $RightLines[$i] } else { "" }
        
        if ($leftRaw.Length -gt $innerWidth) {
            $leftRaw = $leftRaw.Substring(0, $innerWidth - 3) + "..."    
        }
        
        if ($rightRaw.Length -gt $innerWidth) {
            $rightRaw = $rightRaw.Substring(0, $innerWidth - 3) + "..."
        }

        $leftCell = "| " + $leftRaw.PadRight($innerWidth) + " |"
        $rightCell = "| " + $rightRaw.PadRight($innerWidth) + " |"
        Write-Output "$leftCell  $rightCell"
    }

    Write-Output "$border  $border"
}

function Get-PokemonLookup {
    param ([string]$Target)

    $cleaned = $Target.Trim().ToLower()
    if ([string]::IsNullOrWhiteSpace($cleaned)) {
        return
    }
    
    $uri = "https://pokeapi.co/api/v2/pokemon/$cleaned"

    try{
        $data = Invoke-RestMethod -Uri $uri -TimeoutSec 10 -ErrorAction Stop
    }

    catch {
        $statusCode = $null
        if ($_.Exception.Response -and $_.Exception.Response.statusCode) {
            $statusCode = [int]$_.Exception.Response.StatusCode
        }

        if ($statusCode -eq 404) {
            Show-Panels -LeftLines @("Not a Pokemon (not in", "database) for '$cleaned'.") -RightLines @()
            return
        }

        if($statusCode) {
            Show-Panels -LeftLines @("An error occurred", "(status $statusCode).") -RightLines @()
            return              
        }

        Show-Panels -LeftLines @("Network error while", "contacting PokeAPI") -RightLines @()
        return
    }

    $types = ($data.types | ForEach-Object {
        $t = $_.type.name
        $t.Substring(0, 1).ToUpper() + $t.Substring(1)
    }) -join ", "

    $heightMeters = "{0:N1} m" -f ([double]$data.height / 10)
    $weightKilograms = "{0:N1} kg" -f ([double]$data.weight / 10)
    $pokeName = $data.name.Substring(0, 1).ToUpper() + $data.name.Substring(1)

    $leftPanel = @(
        "Name: $pokeName"
        "ID: $($data.id)"
        "Height: $heightMeters"
        "Weight: $weightKilograms"
        "Types: $types"
    )

    $rightPanel = @("Base Stats:")
    foreach ($statEntry in $data.stats) {
        $label = Format-StatLabel -StatName $statEntry.stat.name
        $rightPanel += "${label}: $($statEntry.base_stat)"
    }

    Show-Panels -LeftLines $leftPanel -RightLines $rightPanel -Title "PokeLookup - $pokeName"
}

if(-not [string]::IsNullOrWhiteSpace($Query)) {
    Get-PokemonLookup -Target $Query
    exit
}

Write-Output "PokeLookup! - Type a Pokemon's name or ID!, then press Enter! (Blank line to quit)."
while ($true) {
    $userInput = Read-Host "Enter a Pokemon's name or ID!"
    if ([string]::IsNullOrWhiteSpace($userInput)) {
        break
    }
    Get-PokemonLookup -Target $userInput
}