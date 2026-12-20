-- Types
type Properties = {
    prompt: ProximityPrompt,
    ButtonHeldDown: any,
    CurrentBarSize: any,
    CurrentFrameScaleFactor: any,
    PromptTransparency: any,
    InputFrameScaleFactor: any,
}

-- Services
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

-- Imports
local Config = require(script.Parent.Config)

local function PlaySound(Scope : any, SoundConfig : any, Properties : {[string]: any}?)
	if not Config.Sounds.IsEnabled:Get() then
		return
	end

	local Sound = SoundService:FindFirstChild(SoundConfig.Id:Get())

	if not Sound then
		Sound = Scope:New(Scope:New("Sound", {
			Name = SoundConfig.Id,
			SoundId = SoundConfig.Id,
			Volume = SoundConfig.Volume,
			Parent = SoundService,
		}), Properties or {})
	end

	Sound:Play()
end

local function StopSound(SoundConfig : any)
	local Sound = SoundService:FindFirstChild(SoundConfig.Id:Get())

	if Sound then
		Sound:Stop()
	end
end

return function(Scope : any, Properties : Properties) : {RBXScriptConnection}
    local InputConnections = {}
	local HoldStart = os.clock()

	PlaySound(Scope, Config.Sounds.Appear)

	if Properties.prompt.HoldDuration > 0 then
		InputConnections[#InputConnections + 1] = RunService.RenderStepped:Connect(function(deltaTime)
			local TimeHeldDown = os.clock() - HoldStart

			if not Properties.ButtonHeldDown:Get() then
				Properties.CurrentBarSize:Set(0)
				return
			end

			Properties.CurrentBarSize:Set(math.min(Properties.CurrentBarSize:Get() + deltaTime / Properties.prompt.HoldDuration, 1))

			local HoldSound = SoundService:FindFirstChild(Config.Sounds.Hold.Id:Get())

			if HoldSound then
				HoldSound.PlaybackSpeed = Config.Sounds.Hold.StartPitch:Get() + TimeHeldDown * Config.Sounds.Hold.PitchPerSecond:Get()
			end
		end)

		InputConnections[#InputConnections + 1] = Properties.prompt.PromptButtonHoldBegan:Connect(function()
			HoldStart = os.clock()
			PlaySound(Scope, Config.Sounds.Hold, {
				Looped = true,
			})
			PlaySound(Scope, Config.Sounds.Click)
			Properties.ButtonHeldDown:Set(true)
			Properties.CurrentFrameScaleFactor:Set(Properties.InputFrameScaleFactor:Get())
		end)

		InputConnections[#InputConnections + 1] = Properties.prompt.PromptButtonHoldEnded:Connect(function()
			StopSound(Config.Sounds.Hold)
			Properties.ButtonHeldDown:Set(false)
			Properties.CurrentFrameScaleFactor:Set(1)
		end)
	end

	InputConnections[#InputConnections + 1] = Properties.prompt.Triggered:Connect(function()
		if Properties.prompt.HoldDuration > 0 then
			PlaySound(Scope, Config.Sounds.Trigger)
		else
			PlaySound(Scope, Config.Sounds.Click)
			Properties.ButtonHeldDown:Set(true)

			task.delay(1 / 60, function()
                Properties.ButtonHeldDown:Set(false)
			end)
		end
	end)

	InputConnections[#InputConnections + 1] = Properties.prompt.AncestryChanged:Connect(function(_, Parent)
		if not Parent and Properties.ButtonHeldDown:Get() then
			StopSound(Config.Sounds.Hold)
		end
	end)

    return InputConnections
end
