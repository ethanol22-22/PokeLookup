# Poke-Lookup (PowerShell)

This is a terminal based Pokemon lookup tool written in Powershell that queries the public [PokeAPI](https://pokeapi.co/) database and displays the stats and infomation about the Pokemon, side by side in ASCII panels centred in the middle.

## features

- **Direct mode:** Look up a single Pokemon from the command line. Example: .\Poke-Lookup.ps1 snorlax (or 143).
- **Interactive mode:** Loops the command which allows for muipile searches. Use: .\Poke-Lookup.ps1
- **Displayed infomation:** Displays the name, ID, height(Meters), weight(Kilograms), types, and base stats
- **Errors:** Unknown names/IDs will cause a 404 error code, unexpected HTTPS codes and network errors.

## Requirements

- PowerShell (Windows PowerShell 5.1 or Powershell 7+)
- Internet connection to reach 'https://pokeapi.co'

## Usage

Open the Powershell in the project directory ('poke-lookup-ps')

### Single Lookup

Provide a Pokemon name or Pokedex ID as the first argument;

```powershell
.\Poke-Lookup.ps1 pikachu

or

.\Poke-Lookup.ps1 25
```

### Interactive Lookup
```powershell
.\Poke-Lookup.ps1
```

Type a Pokemon name or ID and press **Enter** to view its stats. Press **Enter** on a blank line to quit.

>**Tip:** If scripts execution is restricted on your mechine, run with '-ExecutionPolicy Bypass':
>```powershell
>powershell -ExecutionPolicy Bypass -File .\Poke-Lookup.ps1 pikachu
>```

## How It Works 

- 'Format-StatLabel': This make the API stat slugs ('hp' or 'special-attack) info better labels ('HP', 'Special Attack').
- 'Shows-Panels': It creates a centered header and two side by side ASCII boxes.
- 'Get-PokemonLookup': Calls 'Invoke-RestMethod' against 'https;//pokeapi.com/api/v2/pokemon/<query>', formats the response, and handles errors.

## Attribution

- Pokemon data is provided by the public database [PokeAPI](https://pokeapi.co/).
