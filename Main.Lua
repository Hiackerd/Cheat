-- FE Cheat GUI mit allen Features - Überarbeitete Version
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)
if not success or not Rayfield then
    warn("Failed to load Rayfield.")
    return
end

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- Variablen
local fly_enabled = false
local noclip_enabled = false
local esp_enabled = false
local xray_enabled = false
local godmode_enabled = false
local infinite_jump_enabled = false
local speed_enabled = false
local jump_power_enabled = false
local invis_on = false

local speed_value = 50
local jump_power_value = 100
local fly_speed_value = 50
local esp_color = Color3.fromRGB(0, 255, 0)
local esp_through_walls = true

local seatTeleportPosition = Vector3.new(-25.95, 400, 3537.55)
local invisSeat = nil

-- GUI erstellen
local Window = Rayfield:CreateWindow({
    Name = "FE Cheat Menu V3.0",
    LoadingTitle = "Lade Cheat Menu...",
    LoadingSubtitle = "Stable Edition",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "FECheatMenu",
        FileName = "Config"
    },
    Discord = {
        Enabled = false,
    },
    KeySystem = false,
})

-- Haupt-Tab
local MainTab = Window:CreateTab("Hauptmenü")

-- UNSICHTBARKEIT Sektion
MainTab:CreateSection("📡 Unsichtbarkeit")

local function toggleInvisibility()
    if invis_on then
        -- Sichtbar machen
        local character = player.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Transparency = 0
                end
            end
        end
        
        -- Sitz entfernen
        if invisSeat then
            invisSeat:Destroy()
            invisSeat = nil
        end
        
        invis_on = false
        Rayfield:Notify({
            Title = "Unsichtbarkeit",
            Content = "Deaktiviert",
            Duration = 2,
        })
    else
        -- Unsichtbar machen
        local character = player.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            local humanoidRootPart = character.HumanoidRootPart
            local savedPos = humanoidRootPart.CFrame
            
            -- Character transparent machen
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.Transparency = 0.7
                end
            end
            
            -- Zum Teleport-Punkt gehen
            task.wait(0.1)
            character:MoveTo(seatTeleportPosition)
            task.wait(0.1)
            
            -- Unsichtbaren Sitz erstellen
            invisSeat = Instance.new("Seat")
            invisSeat.Name = "InvisSeat"
            invisSeat.Transparency = 1
            invisSeat.CanCollide = false
            invisSeat.Anchored = false
            invisSeat.Position = seatTeleportPosition
            invisSeat.Parent = Workspace
            
            -- Sitz an Torso schweißen
            local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
            if torso then
                local weld = Instance.new("Weld")
                weld.Part0 = invisSeat
                weld.Part1 = torso
                weld.C0 = CFrame.new()
                weld.Parent = invisSeat
                
                -- Sitz zurück zur ursprünglichen Position bewegen
                invisSeat.CFrame = savedPos
            end
            
            invis_on = true
            Rayfield:Notify({
                Title = "Unsichtbarkeit",
                Content = "Aktiviert - Für andere am Teleport-Punkt",
                Duration = 3,
            })
        else
            Rayfield:Notify({
                Title = "Fehler",
                Content = "Character nicht gefunden!",
                Duration = 2,
            })
        end
    end
end

MainTab:CreateButton({
    Name = "🎭 Unsichtbar an/aus (F1)",
    Callback = toggleInvisibility
})

-- FLY Sektion
MainTab:CreateSection("🪽 Fly System")

local flyBodyVelocity, flyBodyGyro
local flyConnection

local function toggleFly()
    fly_enabled = not fly_enabled
    
    if fly_enabled then
        local character = player.Character
        if character and character:FindFirstChild("HumanoidRootPart") then
            local root = character.HumanoidRootPart
            
            -- BodyVelocity für Bewegung
            flyBodyVelocity = Instance.new("BodyVelocity")
            flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
            flyBodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
            flyBodyVelocity.P = 1250
            flyBodyVelocity.Parent = root
            
            -- BodyGyro für Ausrichtung
            flyBodyGyro = Instance.new("BodyGyro")
            flyBodyGyro.MaxTorque = Vector3.new(40000, 40000, 40000)
            flyBodyGyro.P = 1250
            flyBodyGyro.CFrame = root.CFrame
            flyBodyGyro.Parent = root
            
            -- Fly Loop
            flyConnection = RunService.Heartbeat:Connect(function()
                if not fly_enabled or not character or not character:FindFirstChild("HumanoidRootPart") then
                    return
                end
                
                local velocity = Vector3.new(0, 0, 0)
                local camera = Workspace.CurrentCamera
                
                -- Vorwärts/Rückwärts (W/S)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    velocity = velocity + camera.CFrame.LookVector * fly_speed_value
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    velocity = velocity - camera.CFrame.LookVector * fly_speed_value
                end
                
                -- Links/Rechts (A/D)
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    velocity = velocity - camera.CFrame.RightVector * fly_speed_value
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    velocity = velocity + camera.CFrame.RightVector * fly_speed_value
                end
                
                -- Hoch/Runter (Space/LeftShift)
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    velocity = velocity + Vector3.new(0, fly_speed_value, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    velocity = velocity - Vector3.new(0, fly_speed_value, 0)
                end
                
                if flyBodyVelocity then
                    flyBodyVelocity.Velocity = velocity
                end
                
                -- Ausrichtung an Kamera
                if flyBodyGyro then
                    flyBodyGyro.CFrame = camera.CFrame
                end
            end)
            
            Rayfield:Notify({
                Title = "Fly",
                Content = "Aktiviert - W/A/S/D + Space/Shift",
                Duration = 3,
            })
        end
    else
        -- Fly deaktivieren
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        if flyBodyVelocity then
            flyBodyVelocity:Destroy()
            flyBodyVelocity = nil
        end
        if flyBodyGyro then
            flyBodyGyro:Destroy()
            flyBodyGyro = nil
        end
        
        Rayfield:Notify({
            Title = "Fly",
            Content = "Deaktiviert",
            Duration = 2,
        })
    end
end

MainTab:CreateButton({
    Name = "🪽 Fly an/aus (F2)",
    Callback = toggleFly
})

MainTab:CreateSlider({
    Name = "Fly Geschwindigkeit",
    Range = {1, 200},
    Increment = 1,
    CurrentValue = fly_speed_value,
    Flag = "FlySpeed",
    Callback = function(value)
        fly_speed_value = value
    end,
})

-- SPEED Sektion
MainTab:CreateSection("⚡ Speed")

local function updateSpeed()
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = speed_enabled and speed_value or 16
        end
    end
end

MainTab:CreateToggle({
    Name = "⚡ Speed Hack",
    CurrentValue = speed_enabled,
    Flag = "SpeedToggle",
    Callback = function(value)
        speed_enabled = value
        updateSpeed()
        Rayfield:Notify({
            Title = "Speed",
            Content = (speed_enabled and "Aktiviert" or "Deaktiviert") .. " - Wert: " .. speed_value,
            Duration = 2,
        })
    end,
})

MainTab:CreateSlider({
    Name = "Speed Wert",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = speed_value,
    Flag = "SpeedValue",
    Callback = function(value)
        speed_value = value
        if speed_enabled then
            updateSpeed()
        end
    end,
})

-- JUMP POWER Sektion
MainTab:CreateSection("🏋️ Jump Power")

local function updateJumpPower()
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.JumpPower = jump_power_enabled and jump_power_value or 50
        end
    end
end

MainTab:CreateToggle({
    Name = "🏋️ Jump Power",
    CurrentValue = jump_power_enabled,
    Flag = "JumpPowerToggle",
    Callback = function(value)
        jump_power_enabled = value
        updateJumpPower()
        Rayfield:Notify({
            Title = "Jump Power",
            Content = (jump_power_enabled and "Aktiviert" or "Deaktiviert") .. " - Wert: " .. jump_power_value,
            Duration = 2,
        })
    end,
})

MainTab:CreateSlider({
    Name = "Jump Power Wert",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = jump_power_value,
    Flag = "JumpPowerValue",
    Callback = function(value)
        jump_power_value = value
        if jump_power_enabled then
            updateJumpPower()
        end
    end,
})

-- INFINITY JUMP Sektion
MainTab:CreateSection("♾️ Infinity Jump")

local infiniteJumpConnection

local function toggleInfinityJump()
    infinite_jump_enabled = not infinite_jump_enabled
    
    if infinite_jump_enabled then
        infiniteJumpConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            if input.KeyCode == Enum.KeyCode.Space then
                local character = player.Character
                if character then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end
            end
        end)
        
        Rayfield:Notify({
            Title = "Infinity Jump",
            Content = "Aktiviert - Drücke Space in der Luft!",
            Duration = 3,
        })
    else
        if infiniteJumpConnection then
            infiniteJumpConnection:Disconnect()
            infiniteJumpConnection = nil
        end
        
        Rayfield:Notify({
            Title = "Infinity Jump",
            Content = "Deaktiviert",
            Duration = 2,
        })
    end
end

MainTab:CreateButton({
    Name = "♾️ Infinity Jump an/aus (F6)",
    Callback = toggleInfinityJump
})

-- NOCLIP Sektion
MainTab:CreateSection("👻 NoClip")

local noclipConnection

local function toggleNoClip()
    noclip_enabled = not noclip_enabled
    
    if noclip_enabled then
        noclipConnection = RunService.Stepped:Connect(function()
            local character = player.Character
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
        
        Rayfield:Notify({
            Title = "NoClip",
            Content = "Aktiviert - Du gehst durch Wände!",
            Duration = 3,
        })
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        
        -- Kollision wieder aktivieren
        local character = player.Character
        if character then
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
        
        Rayfield:Notify({
            Title = "NoClip",
            Content = "Deaktiviert",
            Duration = 2,
        })
    end
end

MainTab:CreateButton({
    Name = "👻 NoClip an/aus (F3)",
    Callback = toggleNoClip
})

-- GODMODE Sektion
MainTab:CreateSection("🛡️ GodMode")

local function toggleGodMode()
    godmode_enabled = not godmode_enabled
    
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if godmode_enabled then
                humanoid.MaxHealth = math.huge
                humanoid.Health = math.huge
            else
                humanoid.MaxHealth = 100
                humanoid.Health = 100
            end
        end
    end
    
    Rayfield:Notify({
        Title = "GodMode",
        Content = godmode_enabled and "Aktiviert - Unsterblich!" or "Deaktiviert",
        Duration = 2,
    })
end

MainTab:CreateButton({
    Name = "🛡️ GodMode an/aus (F5)",
    Callback = toggleGodMode
})

-- ESP Sektion
MainTab:CreateSection("🔍 ESP")

local espHighlights = {}

local function createESP(playerToTrack)
    if espHighlights[playerToTrack] then return end
    
    local character = playerToTrack.Character
    if not character then
        playerToTrack.CharacterAdded:Wait()
        character = playerToTrack.Character
    end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = esp_color
    highlight.OutlineColor = esp_color
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.DepthMode = esp_through_walls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    highlight.Enabled = esp_enabled
    highlight.Parent = character
    
    espHighlights[playerToTrack] = highlight
    
    -- Bei Character-Wechsel
    playerToTrack.CharacterAdded:Connect(function(newChar)
        if espHighlights[playerToTrack] then
            espHighlights[playerToTrack]:Destroy()
        end
        wait(1)
        createESP(playerToTrack)
    end)
end

local function toggleESP()
    esp_enabled = not esp_enabled
    
    if esp_enabled then
        -- ESP für alle Spieler aktivieren
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= player then
                createESP(otherPlayer)
            end
        end
        
        -- Für neue Spieler
        Players.PlayerAdded:Connect(function(newPlayer)
            createESP(newPlayer)
        end)
        
        Rayfield:Notify({
            Title = "ESP",
            Content = "Aktiviert - Spieler werden markiert",
            Duration = 3,
        })
    else
        -- ESP deaktivieren
        for _, highlight in pairs(espHighlights) do
            highlight:Destroy()
        end
        espHighlights = {}
        
        Rayfield:Notify({
            Title = "ESP",
            Content = "Deaktiviert",
            Duration = 2,
        })
    end
end

MainTab:CreateButton({
    Name = "👁️ ESP an/aus (F4)",
    Callback = toggleESP
})

MainTab:CreateColorPicker({
    Name = "ESP Farbe",
    Color = esp_color,
    Flag = "ESPColor",
    Callback = function(color)
        esp_color = color
        for _, highlight in pairs(espHighlights) do
            highlight.FillColor = color
            highlight.OutlineColor = color
        end
    end
})

MainTab:CreateToggle({
    Name = "📡 ESP durch Wände",
    CurrentValue = esp_through_walls,
    Flag = "ESPThroughWalls",
    Callback = function(value)
        esp_through_walls = value
        for _, highlight in pairs(espHighlights) do
            highlight.DepthMode = value and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
        end
    end
})

-- X-RAY Sektion
MainTab:CreateSection("🔦 X-Ray")

local originalTransparency = {}

local function toggleXRay()
    xray_enabled = not xray_enabled
    
    if xray_enabled then
        -- Transparenz speichern und setzen
        for _, part in pairs(Workspace:GetDescendants()) do
            if part:IsA("BasePart") and not part:IsDescendantOf(player.Character) then
                originalTransparency[part] = part.Transparency
                part.LocalTransparencyModifier = 0.7
            end
        end
        
        Rayfield:Notify({
            Title = "X-Ray",
            Content = "Aktiviert - Sieh durch Wände!",
            Duration = 3,
        })
    else
        -- Originale Transparenz wiederherstellen
        for part, transparency in pairs(originalTransparency) do
            if part and part.Parent then
                part.LocalTransparencyModifier = 0
            end
        end
        originalTransparency = {}
        
        Rayfield:Notify({
            Title = "X-Ray",
            Content = "Deaktiviert",
            Duration = 2,
        })
    end
end

MainTab:CreateButton({
    Name = "🔦 X-Ray an/aus",
    Callback = toggleXRay
})

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F1 then
        toggleInvisibility()
    elseif input.KeyCode == Enum.KeyCode.F2 then
        toggleFly()
    elseif input.KeyCode == Enum.KeyCode.F3 then
        toggleNoClip()
    elseif input.KeyCode == Enum.KeyCode.F4 then
        toggleESP()
    elseif input.KeyCode == Enum.KeyCode.F5 then
        toggleGodMode()
    elseif input.KeyCode == Enum.KeyCode.F6 then
        toggleInfinityJump()
    end
end)

-- Character Added Event für Auto-Apply
player.CharacterAdded:Connect(function(character)
    task.wait(1) -- Warten bis Character geladen
    
    -- Unsichtbarkeit
    if invis_on then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.Transparency = 0.7
            end
        end
    end
    
    -- Speed
    if speed_enabled then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = speed_value
        end
    end
    
    -- Jump Power
    if jump_power_enabled then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.JumpPower = jump_power_value
        end
    end
    
    -- GodMode
    if godmode_enabled then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.MaxHealth = math.huge
            humanoid.Health = math.huge
        end
    end
    
    -- ESP neu erstellen
    if esp_enabled then
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= player and not espHighlights[otherPlayer] then
                createESP(otherPlayer)
            end
        end
    end
end)

-- Einstellungen Tab
local SettingsTab = Window:CreateTab("⚙️ Einstellungen")

SettingsTab:CreateSection("Unsichtbarkeit Einstellungen")

SettingsTab:CreateInput({
    Name = "Teleport X Position",
    PlaceholderText = tostring(seatTeleportPosition.X),
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        local num = tonumber(text)
        if num then
            seatTeleportPosition = Vector3.new(num, seatTeleportPosition.Y, seatTeleportPosition.Z)
        end
    end,
})

SettingsTab:CreateInput({
    Name = "Teleport Y Position",
    PlaceholderText = tostring(seatTeleportPosition.Y),
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        local num = tonumber(text)
        if num then
            seatTeleportPosition = Vector3.new(seatTeleportPosition.X, num, seatTeleportPosition.Z)
        end
    end,
})

SettingsTab:CreateInput({
    Name = "Teleport Z Position",
    PlaceholderText = tostring(seatTeleportPosition.Z),
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        local num = tonumber(text)
        if num then
            seatTeleportPosition = Vector3.new(seatTeleportPosition.X, seatTeleportPosition.Y, num)
        end
    end,
})

-- Start-Benachrichtigung
Rayfield:Notify({
    Title = "🎮 FE Cheat Menu V3.0",
    Content = "Geladen! Drücke F1-F6 für Features.\nFly: W/A/S/D + Space/Shift",
    Duration = 5,
})

print("✅ FE Cheat Menu erfolgreich geladen!")
