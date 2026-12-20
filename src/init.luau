--[=[
	Customizable UI that replaces the default for ProximityPrompt instances.

	Every config entry is a Seam Value, so change it with `:Set()`. The README lists them all.

	```lua
	ExpressivePrompts.Config.Background.Color:Set(Color3.new(0, 0, 0))
	ExpressivePrompts.Config.Sounds.IsEnabled:Set(false)
	```

	@class ExpressivePrompts
]=]

local ExpressivePrompts = {}

-- Services
local ProximityPromptService = game:GetService("ProximityPromptService")
local PlayersService = game:GetService("Players")

if not game:IsLoaded() then -- Useful for when loading this from a script in ReplicatedFirst
	game.Loaded:Wait()
end

-- Imports
local Packages = script:FindFirstChild("Packages")
local Seam = if Packages then require(Packages.Seam) else require(script.Parent.Seam)
local Config = require(script.Config)
local NewInputLabel = require(script.NewInputLabel)
local NewInputConnections = require(script.NewInputConnections)
local BuildFrames = require(script.BuildFrames)

-- Variables
local Scope = Seam.Scope(Seam)
local Player = PlayersService.LocalPlayer
local Gui = nil

ExpressivePrompts.Config = Config

local function CreatePrompt(Prompt : ProximityPrompt, InputType : Enum.ProximityPromptInputType)
	local PromptScope = Scope:InnerScope()
	local InputFrameScaleFactor = if InputType == Enum.ProximityPromptInputType.Touch then Config.Motion.TouchPressScale else Config.Motion.PressScale
	local CurrentFrameScaleFactor = PromptScope:Value(1)
	local PromptTransparency = PromptScope:Value(1)
	local ButtonHeldDown = PromptScope:Value(false)
	local CurrentBarSize = PromptScope:Value(0)

	-- Measured from the rendered labels, so custom fonts, rich text, and localization are all counted
	local ActionTextBounds = PromptScope:Value(Vector2.zero)
	local ObjectTextBounds = PromptScope:Value(Vector2.zero)

	local MaxTextWidth = PromptScope:Computed(function(Use)
		return math.max(Use(ActionTextBounds).X, Use(ObjectTextBounds).X)
	end)

	local PromptWidth = PromptScope:Computed(function(Use)
		local BaseWidth = Use(Config.Layout.IconOnlyWidth)
		local ModifiedWidth = Use(MaxTextWidth) + Use(Config.Layout.TextPaddingLeft) + Use(Config.Layout.TextPaddingRight)

		if (Prompt.ActionText ~= nil and Prompt.ActionText ~= "") or (Prompt.ObjectText ~= nil and Prompt.ObjectText ~= "") then
			return ModifiedWidth
		else
			return BaseWidth
		end
	end)

	local ActionTextYOffset = PromptScope:Computed(function(Use)
		local TargetOffset = Use(Config.ActionText.YOffset)

		if Prompt.ObjectText ~= nil and Prompt.ObjectText ~= "" then
			return TargetOffset
		else
			return 0
		end
	end)

	local UISize = PromptScope:Computed(function(Use)
		return UDim2.fromOffset(Use(PromptWidth), Use(Config.Layout.Height))
	end)

	local AspectRatioValue = PromptScope:Computed(function(Use)
		return Use(PromptWidth) / Use(Config.Layout.Height)
	end)

	-- Hook connections (which also control sounds)
	local InputConnections : {RBXScriptConnection} = NewInputConnections(Scope, {
		prompt = Prompt,
		ButtonHeldDown = ButtonHeldDown,
		CurrentBarSize = CurrentBarSize,
		CurrentFrameScaleFactor = CurrentFrameScaleFactor,
		PromptTransparency = PromptTransparency,
		InputFrameScaleFactor = InputFrameScaleFactor,
	})

	-- Make the billboard gui and main frame
	local PromptUI : BillboardGui = PromptScope:New("BillboardGui", {
		Name = `Prompt_{Prompt:GetFullName()}`,
		AlwaysOnTop = Config.Layout.AlwaysOnTop,
		Parent = Gui,
		Adornee = Prompt.Parent,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Size = UISize,

		SizeOffset = PromptScope:Computed(function(Use)
			return Vector2.new(
				Prompt.UIOffset.X / Use(UISize).Width.Offset,
				Prompt.UIOffset.Y / Use(UISize).Height.Offset
			)
		end),

		StudsOffset = PromptScope:Spring(PromptScope:Computed(function(Use)
			return if Use(PromptTransparency) < 1 then Vector3.zero else Use(Config.Motion.SlideOffset)
		end), Config.Springs.Slide.Speed, Config.Springs.Slide.Dampening)
	})

	local Frame : CanvasGroup, ResizeableInputFrame : Frame = unpack(BuildFrames(
		PromptScope,
		Seam,
		Config,
		PromptUI,
		ButtonHeldDown,
		PromptTransparency,
		AspectRatioValue,
		CurrentBarSize,
		CurrentFrameScaleFactor
	))

	-- Make the text labels
	PromptScope:New("TextLabel", {
		Name = "ActionText",
		Size = UDim2.fromScale(1, 1),
		FontFace = Config.ActionText.FontFace,
		TextSize = Config.ActionText.TextSize,
		BackgroundTransparency = 1,
		TextColor3 = Config.ActionText.Color,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Frame,
		Text = Prompt.ActionText,
        AutoLocalize = Prompt.AutoLocalize,
        RootLocalizationTable = Prompt.RootLocalizationTable,
		RichText = true,

		Position = PromptScope:Computed(function(Use)
			return UDim2.new(0.5, Use(Config.Layout.TextPaddingLeft) - Use(PromptWidth) / 2, 0, Use(ActionTextYOffset))
		end),

		TextTransparency = PromptScope:Spring(PromptScope:Computed(function(Use)
			return Use(ButtonHeldDown) and 1 or 0
		end), Config.Springs.TextFade.Speed, Config.Springs.TextFade.Dampening),

		[Seam.FollowProperty "TextBounds"] = ActionTextBounds,
	})

	PromptScope:New("TextLabel", {
		Name = "ObjectText",
		Size = UDim2.fromScale(1, 1),
		FontFace = Config.ObjectText.FontFace,
		TextSize = Config.ObjectText.TextSize,
		BackgroundTransparency = 1,
		TextColor3 = Config.ObjectText.Color,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Frame,
		Text = Prompt.ObjectText,
        AutoLocalize = Prompt.AutoLocalize,
        RootLocalizationTable = Prompt.RootLocalizationTable,
		RichText = true,

		Position = PromptScope:Computed(function(Use)
			return UDim2.new(0.5, Use(Config.Layout.TextPaddingLeft) - Use(PromptWidth) / 2, 0, Use(Config.ObjectText.YOffset))
		end),

		TextTransparency = PromptScope:Spring(PromptScope:Computed(function(Use)
			return Use(ButtonHeldDown) and 1 or 0
		end), Config.Springs.TextFade.Speed, Config.Springs.TextFade.Dampening),

		[Seam.FollowProperty "TextBounds"] = ObjectTextBounds,
	})

	-- Create the input label
	PromptScope:New(ResizeableInputFrame, {
		[Seam.Children] = NewInputLabel(PromptScope, InputType, Prompt, Config)
	})

	-- If the user is on mobile or the prompt is clickable, create click detection
	if InputType == Enum.ProximityPromptInputType.Touch or Prompt.ClickablePrompt then
		local IsButtonDown = false

		PromptScope:New(PromptUI, {
			Active = true,

			[Seam.Children] = {
				PromptScope:New("TextButton", {
					BackgroundTransparency = 1,
					TextTransparency = 1,
					Size = UDim2.fromScale(1, 1),
		
					[PromptScope:OnEvent "InputBegan"] = function(input)
						if
							(
								input.UserInputType == Enum.UserInputType.Touch
								or input.UserInputType == Enum.UserInputType.MouseButton1
							) and input.UserInputState ~= Enum.UserInputState.Change
						then
							Prompt:InputHoldBegin()
							IsButtonDown = true
						end
					end,
		
					[PromptScope:OnEvent "InputEnded"] = function(input)
						if
							input.UserInputType == Enum.UserInputType.Touch
							or input.UserInputType == Enum.UserInputType.MouseButton1
						then
							if IsButtonDown then
								IsButtonDown = false
								Prompt:InputHoldEnd()
							end
						end
					end,
				})
			}
		})
	end

	-- Finish setup
	PromptTransparency:Set(0)
	
	for _, Connection in InputConnections do
		PromptScope:AddObject(Connection)
	end

	-- Return cleanup function for when prompt is destroyed or player walks out of range
	return function()
		ButtonHeldDown:Set(false)
		PromptTransparency:Set(1)

		task.delay(Config.Motion.HideDuration:Get(), function()
			PromptScope:Destroy()
		end)
	end
end

--[=[
	Initializes ExpressivePrompts. Call only one time.
]=]

function ExpressivePrompts.Init()
	if Gui then
		warn("Attempted to call ExpressivePrompts.Init(); already initialized by another script")
		return
	end

	-- All prompts are kept in a single GUI
	Gui = Scope:New("ScreenGui", {
		Name = "ExpressivePromptsGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		Parent = Player:WaitForChild("PlayerGui"),
	})

	-- When a prompt is shown, create the prompt UI
	ProximityPromptService.PromptShown:Connect(function(Prompt : ProximityPrompt, InputType : Enum.ProximityPromptInputType)
		-- We refresh proximity prompts with default style so that we don't show overlapping UI
		if Prompt.Style == Enum.ProximityPromptStyle.Default then
			local LastParent = Prompt.Parent

			Prompt.Style = Enum.ProximityPromptStyle.Custom
			Prompt.Parent = nil

			task.defer(function()
				Prompt.Parent = LastParent
			end)

			return
		end

		-- If it's a custom prompt style, create the prompt UI and hook it up
		local CleanupFunction = CreatePrompt(Prompt, InputType)
		Prompt.PromptHidden:Once(CleanupFunction)
	end)
end

return ExpressivePrompts