
# DataManager

**Version:** 1.0.0  
**Language:** Luau  
**Platform:** Roblox

## Overview

DataManager is an independent persistence library responsible for loading and saving complete player data structures using Roblox DataStoreService.

It does not manage individual fields or depend on gameplay systems.

Its responsibility is limited to:

- Loading player data.
- Saving complete data structures.
- Handling DataStore errors.
- Identifying players through UserId.

## Installation

1. Create a ModuleScript named `DataManager`.
2. Place it inside `ServerScriptService`.
3. Insert the library code.
4. Require it from your server scripts.

```lua
local DataManager = require(
    game.ServerScriptService.DataManager
)
```

## API Reference

### DataManager.Load(player)

Loads the complete data structure associated with a player.

**Parameters:**

| Parameter | Type | Description |
|---|---|---|
| player | Player | Player whose data will be loaded |

**Returns:**

| Value | Description |
|---|---|
| table | Previously saved player data |
| `{}` | No previous data found |
| `nil` | Loading failed |

**Example:**

```lua
local data = DataManager.Load(player)

if not data then
    warn("Failed to load player data")
    return
end
```

### DataManager.Save(player, data)

Saves an entire data structure, replacing the previous stored structure.

**Parameters:**

| Parameter | Type | Description |
|---|---|---|
| player | Player | Data owner |
| data | table | Complete data structure |

**Returns:**

| Value | Description |
|---|---|
| `true` | Save completed successfully |
| `false` | Save failed |

**Example:**

```lua
local data = {
    XP = {
        Level = 10,
        Amount = 2500
    },

    Inventory = {
        "Sword",
        "Potion"
    },

    Economy = {
        Coins = 500
    }
}

local success = DataManager.Save(player, data)

if not success then
    warn("Failed to save player data")
end
```

## Configuration

The library provides two configuration options:

```lua
local CONFIG = {
    StoreName = "PlayerData_v1",
    KeyPrefix = "Player_"
}
```

| Option | Description |
|---|---|
| StoreName | DataStore identifier |
| KeyPrefix | Prefix used to identify player records |

The player's UserId is appended to the prefix.

Example key:

```text
Player_123456789
```

## Architecture

DataManager is designed to work independently of gameplay systems.

Systems such as XP, Inventory and Economy maintain their own runtime data.

A separate integration layer can collect their data into one structure before calling `DataManager.Save()`.

Likewise, after `DataManager.Load()`, the loaded structure can be distributed to the corresponding systems.

```text
Gameplay Systems
       |
       v
  Data Collector
       |
       v
   DataManager
       |
       v
 Roblox DataStore
```

## Behavior

- Saves complete tables rather than individual fields.
- Does not provide methods for modifying individual properties.
- Does not automatically save data.
- Does not automatically load data when players join.
- Does not depend on external gameplay modules.
- Uses `UpdateAsync` for saving.

## Limitations

This version does not implement:

- Session Locking.
- Automatic periodic saving.
- Save request serialization.
- Automatic retries.
- Data version migration.
- Player lifecycle management.

`UpdateAsync` alone does not prevent concurrent servers from overwriting newer player data.

For production environments, Session Locking and additional concurrency protection are recommended.

## DataStore Compatibility

DataStore supports serializable values such as:

- Numbers
- Strings
- Booleans
- Tables containing supported values

Avoid storing:

- Instances
- Functions
- Threads
- Userdata
- Unsupported table structures

## Requirements

- Roblox server environment.
- DataStoreService access.
- Published experience for normal DataStore testing.
- Enable Studio Access to API Services when testing in Studio.

---

**DataManager — Independent Player Data Persistence**
