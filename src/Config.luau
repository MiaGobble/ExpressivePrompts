-- Imports
local Packages = script.Parent:FindFirstChild("Packages")
local Seam = if Packages then require(Packages.Seam) else require(script.Parent.Parent.Seam)

-- Variables
local Scope = Seam.Scope(Seam)

local function NewSpring(speed : number, dampening : number)
	return {
		Speed = Scope:Value(speed),
		Dampening = Scope:Value(dampening),
	}
end

local function NewSound(id : string, volume : number)
	return {
		Id = Scope:Value(id),
		Volume = Scope:Value(volume),
	}
end

return {
	Background = {
		Color = Scope:Value(Color3.new(0.07, 0.07, 0.07)),
		Transparency = Scope:Value(0.5),
		CornerRadius = Scope:Value(UDim.new(0, 16)),
	},

	Layout = {
		Height = Scope:Value(72),
		IconOnlyWidth = Scope:Value(72),
		TextPaddingLeft = Scope:Value(72),
		TextPaddingRight = Scope:Value(24),
		AlwaysOnTop = Scope:Value(true),
	},

	ActionText = {
		Color = Scope:Value(Color3.new(1, 1, 1)),
		FontFace = Scope:Value(Font.fromEnum(Enum.Font.GothamMedium)),
		TextSize = Scope:Value(19),
		YOffset = Scope:Value(9),
	},

	ObjectText = {
		Color = Scope:Value(Color3.new(0.7, 0.7, 0.7)),
		FontFace = Scope:Value(Font.fromEnum(Enum.Font.GothamMedium)),
		TextSize = Scope:Value(14),
		YOffset = Scope:Value(-10),
	},

	ProgressBar = {
		Color = Scope:Value(Color3.new(1, 1, 1)),
		Transparency = Scope:Value(0.5),
		Height = Scope:Value(0.1),
	},

	Shimmer = {
		IsEnabled = Scope:Value(true),
		Rotation = Scope:Value(45),

		Transparency = Scope:Value(NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.5),
			NumberSequenceKeypoint.new(1, 0),
		})),
	},

	Input = {
		Color = Scope:Value(Color3.new(1, 1, 1)),
		KeyImage = Scope:Value("rbxasset://textures/ui/Controls/key_single.png"),
		KeySize = Scope:Value(UDim2.fromOffset(28, 30)),
		KeyIconSize = Scope:Value(UDim2.fromOffset(36, 36)),
		FontFace = Scope:Value(Font.fromEnum(Enum.Font.GothamMedium)),
		TextSize = Scope:Value(14),
		LongTextSize = Scope:Value(12),
		GamepadIconSize = Scope:Value(UDim2.fromOffset(24, 24)),
		TouchImage = Scope:Value("rbxasset://textures/ui/Controls/TouchTapIcon.png"),
		TouchIconSize = Scope:Value(UDim2.fromOffset(25, 31)),
	},

	Motion = {
		RotationStrength = Scope:Value(5),
		HeldWidthScale = Scope:Value(0.5),
		SlideOffset = Scope:Value(Vector3.new(-1, 0, 0)),
		PressScale = Scope:Value(1.33),
		TouchPressScale = Scope:Value(1.6),
		HideDuration = Scope:Value(2),
	},

	Springs = {
		Size = NewSpring(20, 0.4),
		Rotation = NewSpring(30, 0.1),
		AspectRatio = NewSpring(20, 0.4),
		Slide = NewSpring(15, 0.5),
		Fade = NewSpring(30, 1),
		TextFade = NewSpring(30, 1),
		Shimmer = NewSpring(8, 1),
		InputScale = NewSpring(20, 0.7),
	},

	Sounds = {
		IsEnabled = Scope:Value(true),
		Appear = NewSound("rbxassetid://10066931761", 0.35),
		Click = NewSound("rbxassetid://10128760939", 0.35),
		Trigger = NewSound("rbxassetid://10128766965", 0.35),

		Hold = {
			Id = Scope:Value("rbxassetid://421058925"),
			Volume = Scope:Value(0.2),
			StartPitch = Scope:Value(0.5),
			PitchPerSecond = Scope:Value(1),
		},
	},
}
