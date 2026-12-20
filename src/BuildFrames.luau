return function(Scope : any, Seam : any, Config : {}, PromptUI, ButtonHeldDown, PromptTransparency, AspectRatioValue, CurrentBarSize, CurrentFrameScaleFactor) : {any}
	local Frame = Scope:New("CanvasGroup", {
		Size = Scope:Spring(Scope:Computed(function(Use)
			return if Use(ButtonHeldDown) then UDim2.fromScale(Use(Config.Motion.HeldWidthScale), 1) else UDim2.fromScale(1, 1)
		end), Config.Springs.Size.Speed, Config.Springs.Size.Dampening),

		Rotation = Scope:Spring(Scope:Computed(function(Use)
			local RotationStrength = Use(Config.Motion.RotationStrength)

			if Use(ButtonHeldDown) then
				return -RotationStrength
			elseif Use(PromptTransparency) < 1 then
				return 0
			else
				return RotationStrength
			end
		end), Config.Springs.Rotation.Speed, Config.Springs.Rotation.Dampening),
		
		BackgroundTransparency = Config.Background.Transparency,
		GroupTransparency = Scope:Spring(PromptTransparency, Config.Springs.Fade.Speed, Config.Springs.Fade.Dampening),
		BackgroundColor3 = Config.Background.Color,
		Parent = PromptUI,

		[Seam.Children] = {
			Scope:New("UICorner", {
				CornerRadius = Config.Background.CornerRadius,
			}),

			Scope:New("UIAspectRatioConstraint", {
				AspectRatio = Scope:Spring(Scope:Computed(function(Use)
					return Use(ButtonHeldDown) and 1 or Use(AspectRatioValue)
				end), Config.Springs.AspectRatio.Speed, Config.Springs.AspectRatio.Dampening),
			}),

			Scope:New("Frame", {
				Name = "ProgressBar",
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				BorderSizePixel = 0,
				BackgroundColor3 = Config.ProgressBar.Color,
				BackgroundTransparency = Config.ProgressBar.Transparency,
				Size = Scope:Computed(function(Use)
					return UDim2.fromScale(Use(CurrentBarSize), Use(Config.ProgressBar.Height))
				end),
			}),

			Scope:New("UIGradient", {
				Rotation = Config.Shimmer.Rotation,
				Enabled = Config.Shimmer.IsEnabled,
				Transparency = Config.Shimmer.Transparency,

				Offset = Scope:Spring(Scope:Computed(function(Use)
					return Use(PromptTransparency) < 1 and Vector2.new(1, 0) or Vector2.new(-1, 0)
				end), Config.Springs.Shimmer.Speed, Config.Springs.Shimmer.Dampening),
			}),
		},
	})

	local InputFrame = Scope:New("Frame", {
		Name = "InputFrame",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Parent = Frame,
	})

	local ResizeableInputFrame = Scope:New("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Parent = InputFrame,

		[Seam.Children] = {
			Scope:New("UIScale", {
				Scale = Scope:Spring(CurrentFrameScaleFactor, Config.Springs.InputScale.Speed, Config.Springs.InputScale.Dampening),
			}),

			Scope:New("Frame", {
				Name = "RoundFrame",
				Size = UDim2.fromOffset(48, 48),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
		
				[Seam.Children] = {
					Scope:New("UICorner", {
						CornerRadius = UDim.new(0.5, 0),
					}),
				}
			})
		}
	})

	return {Frame, ResizeableInputFrame}
end