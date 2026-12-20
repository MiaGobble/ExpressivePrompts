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
local SoundData = require(script.Parent.SoundData)

local function PlaySound(Scope : any, SoundId : any, Properties : {[string]: any}?)
	local Sound = SoundService:FindFirstChild(SoundId:Get())

	if not Sound then
		Sound = Scope:New(Scope:New("Sound", {
			Name = SoundId,
			SoundId = SoundId,
			Volume = SoundData.SoundVolume,
			Parent = SoundService,
		}), Properties or {})
	end

	Sound:Play()
end

local function StopSound(SoundId)
	local Sound = SoundService:FindFirstChild(SoundId:Get())

	if Sound then
		Sound:Stop()
	end
end

return function(Scope : any, Properties : Properties) : {RBXScriptConnection}
    local InputConnections = {}
	local HoldStart = os.clock()

	PlaySound(Scope, SoundData.AppearSoundId)

	if Properties.prompt.HoldDuration > 0 then
		InputConnections[#InputConnections + 1] = RunService.RenderStepped:Connect(function(deltaTime)
			local TimeHeldDown = os.clock() - HoldStart
	
			if Properties.ButtonHeldDown:Get() then
				Properties.CurrentBarSize:Set(math.min(Properties.CurrentBarSize:Get() + deltaTime / Properties.prompt.HoldDuration, 1))
	
				SoundService:FindFirstChild(SoundData.HoldSoundId:Get()).PlaybackSpeed = 0.5 + TimeHeldDown
			else
				Properties.CurrentBarSize:Set(0)
			end
		end)

		InputConnections[#InputConnections + 1] = Properties.prompt.PromptButtonHoldBegan:Connect(function()
			HoldStart = os.clock()
			PlaySound(Scope, SoundData.HoldSoundId, {
				Looped = true,
				Volume = 0.2,
			})
			PlaySound(Scope, SoundData.ClickSoundId)
			Properties.ButtonHeldDown:Set(true)
			Properties.CurrentFrameScaleFactor:Set(Properties.InputFrameScaleFactor)
		end)

		InputConnections[#InputConnections + 1] = Properties.prompt.PromptButtonHoldEnded:Connect(function()
			StopSound(SoundData.HoldSoundId)
			Properties.ButtonHeldDown:Set(false)
			Properties.CurrentFrameScaleFactor:Set(1)
		end)
	end

	InputConnections[#InputConnections + 1] = Properties.prompt.Triggered:Connect(function()
		if Properties.prompt.HoldDuration > 0 then
			PlaySound(Scope, SoundData.TriggerSoundId)
		else
			PlaySound(Scope, SoundData.ClickSoundId)
			Properties.ButtonHeldDown:Set(true)

			task.delay(1 / 60, function()
                Properties.ButtonHeldDown:Set(false)
			end)
		end
	end)

	InputConnections[#InputConnections + 1] = Properties.prompt.AncestryChanged:Connect(function(_, Parent)
		if not Parent and Properties.ButtonHeldDown:Get() then
			StopSound(SoundData.HoldSoundId)
		end
	end)

    return InputConnections
end