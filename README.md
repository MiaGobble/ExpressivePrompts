# ExpressivePrompts
Customizable UI to replace Roblox's default for ProximityPrompt instances.

This is a fork of an older proximity prompt system previously written with Fusion 0.2. Some changes that were made to this version include:
* Swapping from Fusion 0.2 to Seam, which has faster performance, scopability, and more
* A configuration dictionary, allowing you to change basic properties for animation and appearance easily
* A myriad of bug fixes and stability improvements
* Portability, making it a module instead of a script
* And more!

As of right now it has a similar structure behind-the-scenes as the previous script, but this module will be the one that gets updates, including updates to configuration, backend, and more.

You can install this from [Wally](https://wally.run/package/miagobble/expressive-prompts) or [releases](https://github.com/MiaGobble/ExpressivePrompts/releases).

## How to use this
To get this working, simply insert it into your game, require it on the client, and call `Init()`!

## Configuration
You can change just about everything in `ExpressivePrompts.Config`. Each setting is a [Seam](https://seam.igottic.com/) Value, so set every one with `:Set()`. The best part is that any change can apply live while elements are on your screen!

```lua
local ExpressivePrompts = require(path.to.ExpressivePrompts)

ExpressivePrompts.Config.Background.Color:Set(Color3.fromRGB(30, 20, 40))
ExpressivePrompts.Config.ActionText.FontFace:Set(Font.fromName("Montserrat", Enum.FontWeight.Bold))
ExpressivePrompts.Config.Springs.Size.Speed:Set(30)
ExpressivePrompts.Config.Sounds.IsEnabled:Set(false)

ExpressivePrompts.Init()
```

A value has to keep its type. Fonts are `Font` objects (`Font.fromEnum`, `Font.fromName`), not `Enum.Font`.

### Background
| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `Color` | Color3 | `0.07, 0.07, 0.07` | Background color |
| `Transparency` | number | `0.5` | Background transparency |
| `CornerRadius` | UDim | `UDim.new(0, 16)` | Corner radius of the background |

### Layout
| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `Height` | number | `72` | Height of the prompt in pixels |
| `IconOnlyWidth` | number | `72` | Width of a prompt with no action or object text |
| `TextPaddingLeft` | number | `72` | Space left of the text, where the input icon sits |
| `TextPaddingRight` | number | `24` | Space right of the text |
| `AlwaysOnTop` | boolean | `true` | Whether prompts render through walls |

### ActionText and ObjectText
Both groups have the same options. The action text is the main line, the object text is the smaller line above it.

| Option | Type | Default (action / object) | What it does |
| --- | --- | --- | --- |
| `Color` | Color3 | white / `0.7, 0.7, 0.7` | Text color |
| `FontFace` | Font | Gotham Medium | Text font |
| `TextSize` | number | `19` / `14` | Text size |
| `YOffset` | number | `9` / `-10` | Vertical offset. The action text only moves when there is object text |

### ProgressBar
| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `Color` | Color3 | white | Color of the hold progress bar |
| `Transparency` | number | `0.5` | Transparency of the bar |
| `Height` | number | `0.1` | Height of the bar, as a scale of the prompt height |

### Shimmer
The shine that sweeps across a prompt when it appears.

| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `IsEnabled` | boolean | `true` | Whether the shimmer plays |
| `Rotation` | number | `45` | Angle of the shimmer |
| `Transparency` | NumberSequence | `0 → 0.5 → 0` | Shape of the shimmer gradient |

### Input
The key, button, or tap icon on the left of the prompt.

| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `Color` | Color3 | white | Color of every input icon and key label |
| `KeyImage` | string | Roblox key image | Background image behind keyboard keys |
| `KeySize` | UDim2 | `28 x 30` px | Size of the keyboard key background |
| `KeyIconSize` | UDim2 | `36 x 36` px | Size of icon keys like Shift, Tab, and Enter |
| `FontFace` | Font | Gotham Medium | Font of the key label |
| `TextSize` | number | `14` | Text size of one- and two-character key labels |
| `LongTextSize` | number | `12` | Text size of longer key labels |
| `GamepadIconSize` | UDim2 | `24 x 24` px | Size of gamepad button icons |
| `TouchImage` | string | Roblox tap icon | Icon shown on touch devices |
| `TouchIconSize` | UDim2 | `25 x 31` px | Size of the touch icon |

### Motion
| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `RotationStrength` | number | `5` | How far the prompt tilts while appearing and being held |
| `HeldWidthScale` | number | `0.5` | Width of the prompt while held, as a scale of its normal width |
| `SlideOffset` | Vector3 | `-1, 0, 0` | Where the prompt slides in from and out to, in studs |
| `PressScale` | number | `1.33` | How much the input icon grows when pressed on keyboard and gamepad |
| `TouchPressScale` | number | `1.6` | How much the input icon grows when pressed on touch |
| `HideDuration` | number | `2` | Seconds a hidden prompt is kept around to finish animating out |

### Springs
Every animation has its own `Speed` and `Dampening`, set like `Config.Springs.Size.Speed:Set(30)`.

| Spring | Default speed, dampening | What it animates |
| --- | --- | --- |
| `Size` | `20, 0.4` | Prompt shrinking while held |
| `Rotation` | `30, 0.1` | Prompt tilt |
| `AspectRatio` | `20, 0.4` | Prompt squaring up while held |
| `Slide` | `15, 0.5` | Prompt sliding in and out |
| `Fade` | `30, 1` | Prompt fading in and out |
| `TextFade` | `30, 1` | Text fading out while held |
| `Shimmer` | `8, 1` | Shimmer sweep |
| `InputScale` | `20, 0.7` | Input icon growing when pressed |

### Sounds
`Appear`, `Click`, `Hold`, and `Trigger` each have an `Id` and a `Volume`, set like `Config.Sounds.Click.Id:Set("rbxassetid://123")`.

| Option | Type | Default | What it does |
| --- | --- | --- | --- |
| `IsEnabled` | boolean | `true` | Whether prompts play any sound |
| `Appear` | sound | volume `0.35` | Plays when a prompt appears |
| `Click` | sound | volume `0.35` | Plays on press |
| `Hold` | sound | volume `0.2` | Loops while a hold prompt is held |
| `Trigger` | sound | volume `0.35` | Plays when a hold prompt finishes |
| `Hold.StartPitch` | number | `0.5` | Pitch of the hold sound when the hold starts |
| `Hold.PitchPerSecond` | number | `1` | How fast the hold sound rises in pitch |

### Upgrading from 1.x
2.0 moves to Seam 2 and groups the config, so every config path changed. Values are set with `:Set(x)` instead of `.Value = x`.

| 1.x | 2.0 |
| --- | --- |
| `BackgroundColor`, `BackgroundTransparency` | `Background.Color`, `Background.Transparency` |
| `CornerRadius` (number) | `Background.CornerRadius` (UDim) |
| `TextColor`, `ActionTextSize`, `ActionTextFont`, `ActionTextYOffset` | `ActionText.Color`, `ActionText.TextSize`, `ActionText.FontFace`, `ActionText.YOffset` |
| `SubTextColor`, `ObjectTextSize`, `ObjectTextFont` | `ObjectText.Color`, `ObjectText.TextSize`, `ObjectText.FontFace` |
| `PromptHeight`, `PromptWidth` | `Layout.Height`, `Layout.IconOnlyWidth` |
| `TextPaddingLeft`, `MiddlePadding` | `Layout.TextPaddingLeft`, `Layout.TextPaddingRight` |
| `ProgressBarColor`, `ProgressBarTransparency`, `ProgressBarYScale` | `ProgressBar.Color`, `ProgressBar.Transparency`, `ProgressBar.Height` |
| `ShowShimmer` | `Shimmer.IsEnabled` |
| `MainRotationStrength` | `Motion.RotationStrength` |
| `MainSizeSpring*`, `MainRotationSpring*`, `AspectRatioSpring*`, `GuiOffsetSpring*` | `Springs.Size`, `Springs.Rotation`, `Springs.AspectRatio`, `Springs.Slide` |
| `AppearSoundId`, `ClickSoundId`, `HoldSoundId`, `TriggerSoundId` | `Sounds.Appear.Id`, `Sounds.Click.Id`, `Sounds.Hold.Id`, `Sounds.Trigger.Id` |
| `SoundVolume` | `Volume` on each sound |

`TextColor` used to color the input icon too. That's now `Input.Color`.

# Games Using This
There are a *lot* of games on Roblox that use this library that are on charts. Some notable ones include:
* Mini War
* Sell Ores
* Carve Wood
* Container RNG
* And more!

# SCDS Rating
<img src="./img/oib.png" alt="Alt Text" width="88" height="84">
