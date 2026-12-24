--[[

© Chroma, 2027
Yet another Universal script for Roblox.

Fully open-sourced, and free forever.
I don't really know if I plan on long term support for this project, but I review pull requests and would be glad to add some.

Enjoying the script? Star us on GitHub: github.com/asteroidlordfr/Chroma
                                        ^^ you can also read our source code, open pull requests, and issues.
Comments are placed as **DEV COMMENTS**, it is meant to explain parts of the code, credit contributors and other purposes.

--]]

return {
    Initialize = function(Core, Window)
        local ClientTab = Window:CreateTab("💻 Client")
        local state = {
            currentIndex = 1,
            cycleTimes = {6, 12, 18, 0},
            afkConnection = nil,
            fastInteractConn = nil,
            collisionConn = nil,
            headlessConn = nil
        }
        
        ClientTab:CreateButton({
            Name = "Change Time of Day",
            Callback = function()
                Core.game.Lighting.ClockTime = state.cycleTimes[state.currentIndex]
                state.currentIndex = state.currentIndex + 1
                if state.currentIndex > #state.cycleTimes then state.currentIndex = 1 end
            end
        })
        
        ClientTab:CreateToggle({
            Name = "Anti AFK Kick", CurrentValue = false,
            Callback = function(enabled)
                if enabled then
                    state.afkConnection = Core.LocalPlayer.Idled:Connect(function()
                        Core.VirtualUser:Button2Down(Vector2.new(0,0), Core.Camera.CFrame)
                        task.wait(1)
                        Core.VirtualUser:Button2Up(Vector2.new(0,0), Core.Camera.CFrame)
                    end)
                elseif state.afkConnection then state.afkConnection:Disconnect() state.afkConnection = nil end
            end
        })
        
        ClientTab:CreateSection("Other")

        local storedPrompts = {}
        
        ClientTab:CreateToggle({
            Name = "Fast Interaction",
            CurrentValue = false,
            Callback = function(enabled)
                if enabled then
                    for _, obj in ipairs(Core.workspace:GetDescendants()) do
                        if obj:IsA("ProximityPrompt") then
                            if storedPrompts[obj] == nil then
                                storedPrompts[obj] = obj.HoldDuration
                            end
                            obj.HoldDuration = 0
                        end
                    end
        
                    state.fastInteractConn = Core.workspace.DescendantAdded:Connect(function(obj)
                        if obj:IsA("ProximityPrompt") then
                            if storedPrompts[obj] == nil then
                                storedPrompts[obj] = obj.HoldDuration
                            end
                            obj.HoldDuration = 0
                        end
                    end)
                else
                    if state.fastInteractConn then
                        state.fastInteractConn:Disconnect()
                        state.fastInteractConn = nil
                    end
        
                    for prompt, time in pairs(storedPrompts) do
                        if prompt and prompt.Parent then
                            prompt.HoldDuration = time
                        end
                    end
        
                    table.clear(storedPrompts)
                end
            end
        })

        ClientTab:CreateToggle({
            Name = "No Zoom Limit",
            CurrentValue = false,
            Callback = function(enabled)
                local player = Core.Players.LocalPlayer
                if player then
                    if enabled then
                        player.CameraMaxZoomDistance = 1000000
                    else
                        player.CameraMaxZoomDistance = 128
                    end
                end
            end
        })
    
        ClientTab:CreateToggle({
            Name = "Disable Player Collision", CurrentValue = false,
            Callback = function(stateVal)
                local enabled = stateVal
                local function setCollision(c, collide)
                    if not c then return end
                    for _, part in pairs(c:GetChildren()) do if part:IsA("BasePart") then part.CanCollide = collide end end
                end
                if enabled then
                    for _, pl in pairs(Core.Players:GetPlayers()) do if pl ~= Core.LocalPlayer and pl.Character then setCollision(pl.Character, false) end end
                    state.collisionConn = Core.Players.PlayerAdded:Connect(function(pl)
                        pl.CharacterAdded:Connect(function(c) if enabled then setCollision(c, false) end end)
                    end)
                else
                    for _, pl in pairs(Core.Players:GetPlayers()) do if pl.Character then setCollision(pl.Character, true) end end
                    if state.collisionConn then state.collisionConn:Disconnect() state.collisionConn = nil end
                end
            end
        })

        ClientTab:CreateToggle({
            Name = "Headless", CurrentValue = false,
            Callback = function(enabled)
                local function applyHeadless(char, hide)
                    if not char then return end
                    local head = char:FindFirstChild("Head")
                    if head then
                        if hide then
                            head.Transparency = 1
                            head.LocalTransparencyModifier = 1
                            head.CanCollide = false
                        else
                            head.Transparency = 0
                            head.LocalTransparencyModifier = 0
                            head.CanCollide = true
                        end
                    end
                end

                if enabled then
                    applyHeadless(Core.LocalPlayer.Character, true)
                    if state.headlessConn then state.headlessConn:Disconnect() end
                    state.headlessConn = Core.LocalPlayer.CharacterAdded:Connect(function(char)
                        task.wait(0.2)
                        applyHeadless(char, true)
                    end)
                else
                    if state.headlessConn then state.headlessConn:Disconnect() state.headlessConn = nil end
                    applyHeadless(Core.LocalPlayer.Character, false)
                end
            end
        })
    end
}
