return function(Scope : any, _prompt : ProximityPrompt, Config : {})
    return {
        Scope:New("ImageLabel", {
            Name = "ButtonImage",
            ImageColor3 = Config.Input.Color,
            BackgroundTransparency = 1,
            Size = Config.Input.TouchIconSize,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Image = Config.Input.TouchImage,
        })
    }
end