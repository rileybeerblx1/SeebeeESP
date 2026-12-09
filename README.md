# SeebeeESP

***MADE BY RILEYBEERBLX***

A lightweight, dynamic, and customizable ESP library written in Luau for Roblox client-side environments.

SeebeeESP provides a unified API for object and player visualization, featuring multiple rendering modes, automatic target recovery, runtime customization, and performance-conscious rendering.

Designed for easy integration into custom interfaces, script hubs, development tools, and authorized Roblox experiences.

## Library

- Version: 1.0.0
- Language: Luau
- Environment: Client-side
- Default Mode: Highlight
- Dependencies: None
- Platforms: Desktop and Mobile
- Rendering: Native Roblox Instances

## Loading the Library

Load SeebeeESP as a ModuleScript:

```lua
local ESP = require(path.to.SeebeeESP)
local ESPPlayer = ESP.Player
```

For example, when the module is stored inside ReplicatedStorage:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ESP = require(ReplicatedStorage.SeebeeESP)
local ESPPlayer = ESP.Player
```

The library must be initialized from a client-side environment.

## Features

- Multiple ESP rendering modes
- Object ESP
- Player ESP
- Dynamic target resolution
- Automatic object recovery
- Automatic character respawn handling
- Player joining and leaving detection
- Player death detection
- Live distance calculations
- Custom text support
- Team filtering
- Distance filtering
- Runtime configuration
- Native Roblox rendering
- Shared rendering connection
- Automatic visual cleanup
- Configurable update frequency
- Configurable target resolution interval
- Desktop and mobile support
- Low-end device performance settings
- No external dependencies
- No executor-specific Drawing API dependency

## Rendering Modes

SeebeeESP supports four rendering modes.

| Mode | Description |
| --- | --- |
| Highlight | Native Roblox Highlight with outline and fill. |
| Box | Projected 3D wireframe bounding box. |
| 2D ESP | Screen-space rectangular bounding box. |
| Text | Target name with optional distance information. |

The default mode is `Highlight`.

Mode names are case-insensitive.

The following mode names are also accepted:

```lua
"Highlight"
"highlight"

"Box"
"box"

"2D ESP"
"2DESP"
"2D"

"Text"
"text"
```

# Getting Started

## Object ESP

Create an ESP handler for a specific object.

```lua
local ObjectESP = ESP.new({
    Path = "workspace.YourFolderName.PathName",
    Color = {255, 255, 255},
    CustomTXT = "Gigachad",
    DynamicUpdate = true
})
```

Since no rendering mode was specified, Highlight will automatically be used.

## Player ESP

Create an ESP group that automatically tracks players.

```lua
local ESPPlayer = ESP.Player

local PlayerESP = ESPPlayer.new({
    Enable = true,
    DynamicUpdate = true
})
```

Player ESP automatically handles existing players, new players, departing players, character spawning, character replacement, respawning, and dead characters.

By default, the local player is excluded.

# API Reference

## ESP.new(options)

Creates a new object ESP handler.

### Syntax

```lua
local ObjectESP = ESP.new(options)
```

### Parameters

| Parameter | Type | Required |
| --- | --- | --- |
| options | table | Yes |
| options.Path | string or Instance | Yes |

### Returns

```lua
ESPHandle
```

### Example

```lua
local ObjectESP = ESP.new({
    Path = "workspace.NPCs.Boss",
    Mode = "Highlight",
    Color = Color3.fromRGB(255, 0, 0)
})
```

Supported target types:

- BasePart
- Part
- MeshPart
- UnionOperation
- Model
- NPC character Model

Folders are not directly supported as renderable targets.

## ESP.Player.new(options)

Creates a player ESP group.

### Syntax

```lua
local PlayerESP = ESP.Player.new(options)
```

### Alternative Syntax

```lua
local ESPPlayer = ESP.ESPPlayer

local PlayerESP = ESPPlayer.new(options)
```

Both `ESP.Player` and `ESP.ESPPlayer` reference the same player ESP API.

### Parameters

| Parameter | Type | Required |
| --- | --- | --- |
| options | table | No |

### Returns

```lua
ESPPlayerGroup
```

### Example

```lua
local PlayerESP = ESP.Player.new({
    Enable = true,
    Mode = "Highlight",
    Color = {255, 255, 255},
    DynamicUpdate = true,
    TeamCheck = false,
    IncludeLocalPlayer = false,
    MaxDistance = 1500
})
```

Calling the constructor without options uses the default configuration.

```lua
local PlayerESP = ESP.Player.new()
```

# Configuration Reference

## Complete Object ESP Configuration

```lua
local ObjectESP = ESP.new({
    Path = "workspace.NPCs.Boss",

    Enable = true,
    DynamicUpdate = true,

    Mode = "Highlight",
    Color = {255, 255, 255},

    CustomTXT = "",
    ShowDistance = true,
    MaxDistance = 1500,

    Thickness = 1.5,
    TextSize = 13,

    FillTransparency = 0.8,
    OutlineTransparency = 0,

    AlwaysOnTop = true
})
```

## Complete Player ESP Configuration

```lua
local PlayerESP = ESP.Player.new({
    Enable = true,
    DynamicUpdate = true,

    Mode = "Highlight",
    Color = {255, 255, 255},

    CustomTXT = "",
    ShowDistance = true,
    MaxDistance = 1500,

    Thickness = 1.5,
    TextSize = 13,

    FillTransparency = 0.8,
    OutlineTransparency = 0,

    AlwaysOnTop = true,
    TeamCheck = false,
    IncludeLocalPlayer = false
})
```

## Configuration Options

| Property | Type | Default | Description |
| --- | --- | --- | --- |
| Path | string / Instance | Required for objects | Target object or workspace path. |
| Enable | boolean | true | Enables ESP rendering. |
| DynamicUpdate | boolean | true | Enables automatic target recovery. Always true in v1.0.0. |
| Mode | string | Highlight | Rendering mode. |
| Color | Color3 / table | White | ESP rendering color. |
| CustomTXT | string | Empty | Overrides the displayed target name. |
| ShowDistance | boolean | true | Displays distance in Text mode. |
| MaxDistance | number | 1500 | Maximum rendering distance in studs. |
| Thickness | number | 1.5 | Box outline thickness. |
| TextSize | number | 13 | Text size in pixels. |
| FillTransparency | number | 0.8 | Highlight fill transparency. |
| OutlineTransparency | number | 0 | Highlight outline transparency. |
| AlwaysOnTop | boolean | true | Allows Highlight rendering through obstructions. |
| TeamCheck | boolean | false | Excludes players on the local player's team. |
| IncludeLocalPlayer | boolean | false | Includes the local player in Player ESP. |

## Property Details

### Path

Specifies the target object.

Supported string formats:

```lua
Path = "workspace.NPCs.Boss"
```

```lua
Path = "game.Workspace.NPCs.Boss"
```

```lua
Path = "NPCs.Boss"
```

Direct Instance references are also supported.

```lua
Path = workspace.NPCs.Boss
```

String paths support automatic recovery when a target is destroyed and recreated under the same path.

Direct Instance references track the original instance only.

Path resolution is relative to Workspace.

Objects that contain periods in their names should be passed as direct Instance references.

### Enable

Controls whether ESP is rendered.

```lua
Enable = true
```

```lua
Enable = false
```

Disabled handlers remain registered and can be enabled again without creating another handler.

### DynamicUpdate

Controls the library's automatic target recovery behavior.

```lua
DynamicUpdate = true
```

In v1.0.0, DynamicUpdate is always enabled internally.

Setting it to false does not disable dynamic updates.

### Mode

Specifies the rendering mode.

```lua
Mode = "Highlight"
```

Available modes:

```lua
"Highlight"
"Box"
"2D ESP"
"Text"
```

### Color

Supports Roblox Color3 values.

```lua
Color = Color3.fromRGB(255, 0, 0)
```

Supports RGB tables.

```lua
Color = {255, 0, 0}
```

Supports named RGB tables.

```lua
Color = {
    R = 255,
    G = 0,
    B = 0
}
```

The default color is white.

### CustomTXT

Overrides the displayed name in Text mode.

```lua
CustomTXT = "Legendary Boss"
```

Leave it empty to use the original object name or player username.

```lua
CustomTXT = ""
```

### ShowDistance

Displays the distance beside the target name in Text mode.

```lua
ShowDistance = true
```

Example output:

```text
Legendary Boss [128 studs]
```

Disable distance information:

```lua
ShowDistance = false
```

Example output:

```text
Legendary Boss
```

### MaxDistance

Specifies the maximum rendering distance in studs.

```lua
MaxDistance = 1000
```

Targets beyond the specified distance will not be rendered.

Set the value to zero to remove the distance limit.

```lua
MaxDistance = 0
```

Unlimited rendering distance may increase rendering overhead.

Distance is measured from the local character's HumanoidRootPart.

If the HumanoidRootPart is unavailable, the camera position is used instead.

### Thickness

Controls the line thickness for Box and 2D ESP modes.

```lua
Thickness = 2
```

Supported range:

```text
Minimum: 1
Maximum: 6
Default: 1.5
```

### TextSize

Controls the text size in Text mode.

```lua
TextSize = 16
```

Supported range:

```text
Minimum: 10
Maximum: 32
Default: 13
```

### FillTransparency

Controls Highlight fill transparency.

```lua
FillTransparency = 0.8
```

Supported range:

```text
0 = Completely visible
1 = Completely transparent
```

For outline-only Highlights:

```lua
FillTransparency = 1
OutlineTransparency = 0
```

### OutlineTransparency

Controls Highlight outline transparency.

```lua
OutlineTransparency = 0
```

Supported range:

```text
0 = Completely visible
1 = Completely transparent
```

### AlwaysOnTop

Controls Highlight depth behavior.

```lua
AlwaysOnTop = true
```

When false, Highlights respect object occlusion.

```lua
AlwaysOnTop = false
```

This property only affects Highlight mode.

Box, 2D ESP, and Text use screen-space rendering and do not perform obstruction raycasts.

### TeamCheck

Filters players belonging to the local player's team.

```lua
TeamCheck = true
```

This property only applies to Player ESP.

Team filtering is applied when the local player has an assigned team.

### IncludeLocalPlayer

Includes the local player in Player ESP rendering.

```lua
IncludeLocalPlayer = true
```

The local player is excluded by default.

# Object ESP Methods

All setter methods return the original ESP handler, allowing method chaining.

## SetEnabled(enabled)

Enables or disables an existing ESP handler.

```lua
ObjectESP:SetEnabled(true)
```

```lua
ObjectESP:SetEnabled(false)
```

### Parameters

| Parameter | Type |
| --- | --- |
| enabled | boolean |

### Returns

```lua
ESPHandle
```

## SetMode(mode)

Changes the rendering mode at runtime.

```lua
ObjectESP:SetMode("Highlight")
```

```lua
ObjectESP:SetMode("Box")
```

```lua
ObjectESP:SetMode("2D ESP")
```

```lua
ObjectESP:SetMode("Text")
```

Existing visuals are automatically replaced when the mode changes.

### Parameters

| Parameter | Type |
| --- | --- |
| mode | string |

### Returns

```lua
ESPHandle
```

## SetColor(color)

Changes the ESP rendering color.

```lua
ObjectESP:SetColor({255, 0, 0})
```

```lua
ObjectESP:SetColor(Color3.fromRGB(0, 255, 0))
```

```lua
ObjectESP:SetColor({
    R = 0,
    G = 128,
    B = 255
})
```

### Parameters

| Parameter | Type |
| --- | --- |
| color | Color3 or table |

### Returns

```lua
ESPHandle
```

## SetText(text)

Updates the displayed custom text.

```lua
ObjectESP:SetText("New Target")
```

Restore the original target name:

```lua
ObjectESP:SetText("")
```

### Parameters

| Parameter | Type |
| --- | --- |
| text | string |

### Returns

```lua
ESPHandle
```

This method updates the displayed name in Text mode.

## SetMaxDistance(distance)

Updates the maximum rendering distance.

```lua
ObjectESP:SetMaxDistance(500)
```

Remove the distance limit:

```lua
ObjectESP:SetMaxDistance(0)
```

### Parameters

| Parameter | Type |
| --- | --- |
| distance | number |

### Returns

```lua
ESPHandle
```

Negative distances are clamped to zero.

## SetPath(path)

Changes the target of an existing object ESP handler.

```lua
ObjectESP:SetPath("workspace.NPCs.NewBoss")
```

Direct instances are supported.

```lua
ObjectESP:SetPath(workspace.NPCs.NewBoss)
```

The previous target visual is automatically removed.

The handler will resolve and render the new target.

### Parameters

| Parameter | Type |
| --- | --- |
| path | string or Instance |

### Returns

```lua
ESPHandle
```

This method is not available for Player ESP groups.

## Destroy()

Permanently destroys an object ESP handler.

```lua
ObjectESP:Destroy()
```

This method:

- Removes associated visual instances.
- Unregisters the ESP handler.
- Clears the current target reference.
- Allows shared resources to be cleaned up when idle.

Destroyed handlers cannot be reactivated.

Create a new handler using ESP.new() if needed.

### Returns

```lua
nil
```

# Player ESP Methods

Player ESP groups provide methods that apply changes to all tracked players.

Group settings also apply to players who join afterward.

## SetEnabled(enabled)

Enables or disables the entire Player ESP group.

```lua
PlayerESP:SetEnabled(true)
```

```lua
PlayerESP:SetEnabled(false)
```

### Returns

```lua
ESPPlayerGroup
```

## SetMode(mode)

Changes the rendering mode for all tracked players.

```lua
PlayerESP:SetMode("Highlight")
```

```lua
PlayerESP:SetMode("Box")
```

```lua
PlayerESP:SetMode("2D ESP")
```

```lua
PlayerESP:SetMode("Text")
```

### Returns

```lua
ESPPlayerGroup
```

## SetColor(color)

Updates the rendering color for all tracked players.

```lua
PlayerESP:SetColor({0, 170, 255})
```

### Returns

```lua
ESPPlayerGroup
```

## SetText(text)

Overrides the displayed name for all tracked players.

```lua
PlayerESP:SetText("Player")
```

Restore individual usernames:

```lua
PlayerESP:SetText("")
```

### Returns

```lua
ESPPlayerGroup
```

## SetMaxDistance(distance)

Updates the maximum rendering distance for all tracked players.

```lua
PlayerESP:SetMaxDistance(1000)
```

### Returns

```lua
ESPPlayerGroup
```

## Destroy()

Permanently destroys the Player ESP group.

```lua
PlayerESP:Destroy()
```

This method:

- Removes all associated player visuals.
- Destroys all member ESP handlers.
- Disconnects PlayerAdded listeners.
- Disconnects PlayerRemoving listeners.
- Disconnects character lifecycle listeners.
- Unregisters the Player ESP group.

### Returns

```lua
nil
```

# Global Library Functions

## ESP.Configure(options)

Updates global library performance settings.

These settings apply to every active ESP handler and group.

```lua
ESP.Configure({
    UpdateRate = 30,
    ResolveInterval = 0.25
})
```

### Configuration

| Property | Type | Default | Minimum | Maximum |
| --- | --- | --- | --- | --- |
| UpdateRate | number | 30 | 5 | 60 |
| ResolveInterval | number | 0.25 | 0.1 | 5 |

### UpdateRate

Specifies the maximum target frequency of the shared rendering loop.

```lua
ESP.Configure({
    UpdateRate = 30
})
```

Measured in updates per second.

The actual update frequency depends on the client's rendering frame rate and workload.

### ResolveInterval

Specifies the interval between periodic target path resolution checks.

```lua
ESP.Configure({
    ResolveInterval = 0.5
})
```

Measured in seconds.

Invalid or removed targets may be checked sooner.

Lower values provide faster target discovery but increase lookup frequency.

### Returns

```lua
nil
```

## ESP.DestroyAll()

Destroys all object ESP handlers and Player ESP groups created by the library.

```lua
ESP.DestroyAll()
```

This method:

- Destroys all Player ESP groups.
- Destroys all remaining Object ESP handlers.
- Removes all managed visual instances.
- Disconnects the shared rendering connection.
- Removes the shared ScreenGui.
- Removes the shared visual folder.
- Disconnects managed player lifecycle listeners.

The library remains available for reuse afterward.

```lua
ESP.DestroyAll()

local ObjectESP = ESP.new({
    Path = "workspace.Boss"
})
```

### Returns

```lua
nil
```

## ESP.Version

Returns the current library version through a public string property.

```lua
print(ESP.Version)
```

Output:

```text
1.0.0
```

Type:

```lua
string
```

# Complete API List

## Library

```lua
ESP.Version
ESP.new(options)
ESP.Player.new(options)
ESP.ESPPlayer.new(options)
ESP.Configure(options)
ESP.DestroyAll()
```

## Object ESP

```lua
ObjectESP:SetEnabled(enabled)
ObjectESP:SetMode(mode)
ObjectESP:SetColor(color)
ObjectESP:SetText(text)
ObjectESP:SetMaxDistance(distance)
ObjectESP:SetPath(path)
ObjectESP:Destroy()
```

## Player ESP

```lua
PlayerESP:SetEnabled(enabled)
PlayerESP:SetMode(mode)
PlayerESP:SetColor(color)
PlayerESP:SetText(text)
PlayerESP:SetMaxDistance(distance)
PlayerESP:Destroy()
```

Methods beginning with an underscore are internal implementation methods and are not part of the supported public API.

# Usage Examples

## Highlight ESP

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Mode = "Highlight",
    Color = {170, 85, 255},
    FillTransparency = 0.8,
    OutlineTransparency = 0,
    AlwaysOnTop = true
})
```

## Box ESP

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Mode = "Box",
    Color = {255, 255, 255},
    Thickness = 1.5
})
```

## 2D ESP

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Mode = "2D ESP",
    Color = {0, 170, 255},
    Thickness = 2
})
```

## Text ESP

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Mode = "Text",
    Color = {255, 255, 255},
    CustomTXT = "Legendary Boss",
    TextSize = 14,
    ShowDistance = true
})
```

## Player Text ESP

```lua
local PlayerESP = ESP.Player.new({
    Enable = true,
    Mode = "Text",
    Color = {255, 255, 255},
    ShowDistance = true,
    TextSize = 13,
    IncludeLocalPlayer = false
})
```

## Multiple Object Targets

Create separate handlers for multiple targets.

```lua
local Targets = {
    "workspace.NPCs.Boss",
    "workspace.NPCs.Enemy",
    "workspace.Items.Chest"
}

local Handlers = {}

for _, Path in ipairs(Targets) do
    Handlers[#Handlers + 1] = ESP.new({
        Path = Path,
        Mode = "Highlight",
        Color = {255, 255, 255}
    })
end
```

Remove all handlers from the collection:

```lua
for _, Handler in ipairs(Handlers) do
    Handler:Destroy()
end

table.clear(Handlers)
```

## Multiple Rendering Modes

Each handler supports one rendering mode at a time.

To display multiple modes simultaneously, create separate handlers for the same target.

```lua
local Target = "workspace.Boss"

local HighlightESP = ESP.new({
    Path = Target,
    Mode = "Highlight",
    Color = {170, 85, 255}
})

local TextESP = ESP.new({
    Path = Target,
    Mode = "Text",
    CustomTXT = "Boss",
    Color = {255, 255, 255},
    ShowDistance = true
})
```

Using multiple modes increases rendering overhead.

## Method Chaining

SeebeeESP supports method chaining.

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss"
})

ObjectESP
    :SetMode("Text")
    :SetColor({170, 85, 255})
    :SetText("Legendary Boss")
    :SetMaxDistance(1000)
    :SetEnabled(true)
```

Player ESP also supports method chaining.

```lua
PlayerESP
    :SetMode("Highlight")
    :SetColor({255, 255, 255})
    :SetMaxDistance(1500)
    :SetEnabled(true)
```

## Toggle Integration

Create the handler once and reuse it.

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Enable = false
})

local function OnToggleChanged(Value)
    ObjectESP:SetEnabled(Value)
end
```

## Dropdown Integration

```lua
local function OnModeChanged(Value)
    ObjectESP:SetMode(Value)
end
```

Available dropdown options:

```lua
local Modes = {
    "Highlight",
    "Box",
    "2D ESP",
    "Text"
}
```

## Color Picker Integration

```lua
local function OnColorChanged(Color)
    ObjectESP:SetColor(Color)
end
```

## Distance Slider Integration

```lua
local function OnDistanceChanged(Value)
    ObjectESP:SetMaxDistance(Value)
end
```

## Text Input Integration

```lua
local function OnTextChanged(Value)
    ObjectESP:SetText(Value)
end
```

## Interface Unload Integration

Destroy all SeebeeESP resources when unloading your interface.

```lua
local function OnUnload()
    ESP.DestroyAll()
end
```

# Dynamic Update System

SeebeeESP includes automatic target resolution and recovery.

## Object ESP Lifecycle

```text
Initialize Handler
       |
       v
Resolve Target Path
       |
       v
Check Target Availability
       |
       +-- Missing --> Wait for Resolution Check
       |                        |
       |                        v
       |                 Resolve Target Again
       |
       v
Create Rendering Instance
       |
       v
Update Position and Distance
       |
       v
Monitor Target Availability
       |
       +-- Removed --> Clear or Hide Visual
                                |
                                v
                         Resolve Target Again
```

String-path targets are automatically rediscovered when they return to the same workspace path.

The library only tracks objects available to the local Roblox client.

## Player ESP Lifecycle

Player ESP monitors:

- Existing players
- PlayerAdded
- PlayerRemoving
- CharacterAdded
- CharacterRemoving
- Character replacement
- Humanoid health
- Team changes during updates
- Rendering distance

Dead characters are hidden automatically.

When a player respawns, their new character is automatically resolved.

When a player leaves, their associated ESP resources and character listeners are removed.

# Performance

SeebeeESP uses a shared rendering architecture to reduce unnecessary connections and visual allocations.

## Optimization Features

### Shared Rendering Connection

All ESP handlers use one shared RunService.PreRender connection.

A separate rendering connection is not created for every target.

### Throttled Path Resolution

Object paths are resolved periodically instead of being searched during every rendering update.

### Distance Culling

Targets beyond their configured maximum rendering distance are hidden.

### Screen-Space Culling

Box and 2D ESP skip rendering when their projected bounds are outside the viewport.

Text rendering is hidden when its projected position is outside the viewport.

### Near-Plane Handling

Box rendering is hidden when bounding-box corners cross the camera's near plane.

This helps prevent excessively large or distorted rectangles.

### Visual Reuse

Screen-space visuals are reused during rendering updates.

Visuals may be recreated when their rendering mode, color, target, or enabled state changes.

### Highlight Resource Management

Hidden Highlight instances are destroyed when appropriate to release renderer resources.

### Event-Driven Player Tracking

Player and character lifecycle events are used alongside periodic updates.

### Automatic Cleanup

Shared rendering resources are cleaned up when no registered handlers or groups remain.

# Performance Presets

These presets are suggested configurations, not measured device benchmarks.

## Low-End Devices

Recommended starting point for devices with limited rendering performance.

```lua
ESP.Configure({
    UpdateRate = 15,
    ResolveInterval = 0.5
})
```

Suggested object configuration:

```lua
local ObjectESP = ESP.new({
    Path = "workspace.Boss",
    Mode = "Highlight",
    MaxDistance = 500
})
```

## Balanced

Default general-purpose configuration.

```lua
ESP.Configure({
    UpdateRate = 30,
    ResolveInterval = 0.25
})
```

## High Performance

For devices capable of sustaining higher frame rates.

```lua
ESP.Configure({
    UpdateRate = 60,
    ResolveInterval = 0.15
})
```

## Extreme Performance Saving

Reduces update frequency further.

```lua
ESP.Configure({
    UpdateRate = 5,
    ResolveInterval = 1
})
```

## Performance Comparison

| Preset | Update Rate | Resolution Interval |
| --- | --- | --- |
| Extreme Saving | 5 | 1 second |
| Low-End | 15 | 0.5 seconds |
| Balanced | 30 | 0.25 seconds |
| High Performance | 60 | 0.15 seconds |

# Rendering Architecture

SeebeeESP uses native Roblox instances for rendering.

## Highlight

Uses:

```lua
Instance.new("Highlight")
```

## Box

Uses:

```lua
Instance.new("Frame")
```

Twelve projected lines represent the edges of a 3D bounding box.

## 2D ESP

Uses:

```lua
Instance.new("Frame")
Instance.new("UIStroke")
```

## Text

Uses:

```lua
Instance.new("TextLabel")
```

## Shared Visual Containers

Screen-space rendering is managed inside:

```text
Players
└── LocalPlayer
    └── PlayerGui
        └── SeebeeESP_Overlay
```

Highlight rendering is managed inside:

```text
Workspace
└── SeebeeESP_Visuals
```

# Roblox APIs

SeebeeESP uses the following native Roblox services:

```lua
game:GetService("Players")
game:GetService("RunService")
game:GetService("Workspace")
```

Important rendering and lifecycle APIs include:

```lua
RunService.PreRender
Workspace.CurrentCamera

Players:GetPlayers()
Players.PlayerAdded
Players.PlayerRemoving

Player.CharacterAdded
Player.CharacterRemoving

Camera:WorldToViewportPoint()

Model:GetBoundingBox()
Model:GetPivot()

Instance:FindFirstChild()
Instance:FindFirstChildOfClass()
Instance:FindFirstChildWhichIsA()
Instance:IsDescendantOf()
Instance:IsA()
Instance:Destroy()
```

Native Roblox data types used:

```lua
Color3
Vector2
Vector3
CFrame
UDim2
```

No external rendering packages are required.

# Compatibility

| Environment | Status |
| --- | --- |
| Roblox Studio Client | Designed to support |
| Roblox LocalScript | Designed to support |
| Desktop | Designed to support |
| Android | Designed to support |
| iOS | Designed to support |
| Server Script | Not supported |
| Executor Environments | Not individually verified |

SeebeeESP requires a client-side environment with access to the standard Roblox APIs used by the module.

Compatibility with individual environments is not guaranteed.

# Limitations

- Only BasePart and Model targets are supported.
- Only client-replicated objects can be tracked.
- Roblox streaming may temporarily remove targets.
- String paths can recover recreated targets.
- Direct Instance references cannot discover replacement instances automatically.
- Each ESP handler supports one rendering mode at a time.
- Text and distance information are displayed only in Text mode.
- TeamCheck applies only to Player ESP.
- AlwaysOnTop affects only Highlight mode.
- Highlight rendering is subject to Roblox renderer limits.
- Screen-space rendering does not perform obstruction checks.
- Some configuration properties can only be specified during initialization.
- Individual executor compatibility has not been verified.
- Performance varies depending on device, target count, and rendering mode.
- DynamicUpdate cannot be disabled in v1.0.0.

# Troubleshooting

## ESP Is Not Appearing

Verify that:

- The module is running on the client.
- The target path is correct.
- The target is a BasePart or Model.
- The target exists on the local client.
- Enable is set to true.
- The target is within MaxDistance.
- The current camera is available.

## Object ESP Disappears After Respawn

Use a string path instead of a direct Instance reference when the object may be destroyed and recreated.

```lua
Path = "workspace.NPCs.Boss"
```

## Text Is Not Appearing

Ensure Text mode is selected.

```lua
ObjectESP:SetMode("Text")
```

## Player ESP Does Not Display Teammates

Check whether TeamCheck was enabled during initialization.

```lua
TeamCheck = false
```

## ESP Causes Frame Drops

Try reducing the update frequency and rendering distance.

```lua
ESP.Configure({
    UpdateRate = 15,
    ResolveInterval = 0.5
})

ObjectESP:SetMaxDistance(500)
```

Avoid creating duplicate handlers every time a toggle is changed.

## ESP Remains Registered After Disabling

Disabling a handler is not the same as destroying it.

Disable temporarily:

```lua
ObjectESP:SetEnabled(false)
```

Remove permanently:

```lua
ObjectESP:Destroy()
```

## Removing All ESP

```lua
ESP.DestroyAll()
```

# Changelog

## v1.0.0

Initial release.

### Added

- Object ESP
- Player ESP
- Highlight rendering
- 3D Box rendering
- 2D ESP rendering
- Text rendering
- Live distance display
- Custom text configuration
- Dynamic path resolution
- Automatic object recovery
- Automatic player tracking
- Character respawn handling
- Player death detection
- Team filtering
- Distance filtering
- Runtime mode switching
- Runtime color customization
- Runtime target replacement
- Method chaining
- Shared rendering connection
- Configurable performance settings
- Native Roblox rendering
- Automatic visual cleanup
- Global destruction API

# Development Status

SeebeeESP v1.0.0 is an initial implementation.

The library is designed to be lightweight, reusable, and easy to integrate.

Runtime testing, device benchmarks, and environment-specific compatibility testing should be performed before production deployment.

# Responsible Usage

Use SeebeeESP only in Roblox experiences where you have permission to run custom visualization tools.

Users are responsible for complying with Roblox Terms of Use and individual experience rules.

# License

## MIT License

# SeebeeESP

Lightweight. Dynamic. Customizable.

One library. Multiple rendering modes. Unified API.
