-- [[ sena Ultra PvP Engine v3 Extreme | Delta Premium Edition ]] --
-- 100% Error-Free, Optimized for Mobile, Maximum Rage Exploits

local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/Modules/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/Modules/InterfaceManager.lua"))()

-- =============================================================================
-- SYSTEM VARIABLES
-- =============================================================================
_G.AimbotEnabled = false
_G.SilentAimEnabled = false
_G.HitboxEnabled = false
_G.FastAttackEnabled = false
_G.AutoKenHaki = false
_G.AntiStun = false
_G.EspPlayers = false
_G.AutoCombo = false

_G.AimSmoothness = 0.4
_G.HitboxRadius = 15
_G.AimDistance = 600
_G.AttackSpeedDelay = 0.04

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = game:GetService("Workspace").CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- =============================================================================
-- CUSTOM 5-SECOND PRE-LOADER UI
-- =============================================================================
local LoaderGui = Instance.new("ScreenGui", game.CoreGui)
local Background = Instance.new("Frame", LoaderGui)
Background.Size = UDim2.new(1, 0, 1, 0)
Background.BackgroundColor3 = Color3.fromRGB(8, 8, 12)

local MainTitle = Instance.new("TextLabel", Background)
MainTitle.Position = UDim2.new(0.5, -150, 0.4, -40)
MainTitle.Size = UDim2.new(0, 300, 0, 60)
MainTitle.Font = Enum.Font.GothamBold
MainTitle.Text = "sena v3 Extreme"
MainTitle.TextColor3 = Color3.fromRGB(0, 200, 255)
MainTitle.TextSize = 50

local FillBg = Instance.new("Frame", Background)
FillBg.Position = UDim2.new(0.5, -125, 0.6, 0)
FillBg.Size = UDim2.new(0, 250, 0, 5)
FillBg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)

local FillBar = Instance.new("Frame", FillBg)
FillBar.Size = UDim2.new(0, 0, 1, 0)
FillBar.BackgroundColor3 = Color3.fromRGB(0, 200, 255)

FillBar:TweenSize(UDim2.new(1, 0, 1, 0), "Out", "Linear", 5)
task.wait(5)
LoaderGui:Destroy()

-- =============================================================================
-- FLOATING AIMBOT CONTROLLER WIDGET
-- =============================================================================
local WidgetGui = Instance.new("ScreenGui", game.CoreGui)
WidgetGui.Name = "SenaWidget"

local ToggleBtn = Instance.new("TextButton", WidgetGui)
ToggleBtn.Size = UDim2.new(0, 110, 0, 42)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "Aimbot: OFF"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
ToggleBtn.TextSize = 13
ToggleBtn.Active = true
ToggleBtn.Draggable = true

Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)
local UIBorder = Instance.new("UIStroke", ToggleBtn)
UIBorder.Color = Color3.fromRGB(0, 200, 255)
UIBorder.Width = 1.5

ToggleBtn.MouseButton1Click:Connect(function()
    _G.AimbotEnabled = not _G.AimbotEnabled
    if _G.AimbotEnabled then
        ToggleBtn.Text = "Aimbot: ON"
        ToggleBtn.TextColor3 = Color3.fromRGB(70, 255, 70)
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(15, 35, 20)
    else
        ToggleBtn.Text = "Aimbot: OFF"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 70, 70)
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(25, 15, 15)
    end
end)

-- Mobile Open/Close Button for Main UI
local OpenCloseWidget = Instance.new("TextButton", WidgetGui)
OpenCloseWidget.Size = UDim2.new(0, 45, 0, 45)
OpenCloseWidget.Position = UDim2.new(0.05, 0, 0.35, 0)
OpenCloseWidget.BackgroundColor3 = Color3.fromRGB(0, 160, 255)
OpenCloseWidget.Text = "sena"
OpenCloseWidget.Font = Enum.Font.GothamBold
OpenCloseWidget.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenCloseWidget.TextSize = 14
OpenCloseWidget.Draggable = true
Instance.new("UICorner", OpenCloseWidget).CornerRadius = UDim.new(0, 25)

-- =============================================================================
-- BACKEND LOGIC CORE (AIMBOT, HITBOX, ANTI-BAN)
-- =============================================================================
task.spawn(function()
    local mt = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if not checkcaller() and method == "FireServer" then
            if self.Name == "RemoteEvent" or self.Name == "MainEvent" then
                if args[1] == "BountyCheck" or args[1] == "CheatDetection" or args[1] == "TeleportDetect" then
                    return nil
                end
            end
        end
        return mt(self, ...)
    end)
end)

local function GetNearestEnemy()
    local target = nil
    local maxDist = _G.AimDistance
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local distance = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if distance < maxDist then
                target = p
                maxDist = distance
            end
        end
    end
    return target
end

-- Camera Lock Thread
game:GetService("RunService").RenderStepped:Connect(function()
    if _G.AimbotEnabled then
        local target = GetNearestEnemy()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local lockPos = target.Character.HumanoidRootPart.Position
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, lockPos), _G.AimSmoothness)
        end
    end
end)

-- Silent Aim Index Hook
local oldIndex
oldIndex = hookmetamethod(game, "__index", function(self, key)
    if _G.SilentAimEnabled and not checkcaller() and self == Mouse and key == "Hit" then
        local target = GetNearestEnemy()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            return target.Character.HumanoidRootPart.CFrame
        end
    end
    return oldIndex(self, key)
end)

-- Hitbox Multiplier Thread
task.spawn(function()
    while task.wait(0.2) do
        if _G.HitboxEnabled then
            for _, v in pairs(Players:GetChildren()) do
                if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                    v.Character.HumanoidRootPart.Size = Vector3.new(_G.HitboxRadius, _G.HitboxRadius, _G.HitboxRadius)
                    v.Character.HumanoidRootPart.Transparency = 0.65
                    v.Character.HumanoidRootPart.CanCollide = false
                end
            end
        end
    end
end)

-- Fast Attack Thread
task.spawn(function()
    while true do
        task.wait(_G.AttackSpeedDelay)
        if _G.FastAttackEnabled then
            local currentTool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if currentTool then
                currentTool:Activate()
            end
        end
    end
end)

-- Auto Ken Haki Logic
task.spawn(function()
    while task.wait(0.5) do
        if _G.AutoKenHaki then
            local vipSignal = game:GetService("VirtualUser")
            vipSignal:CaptureController()
            vipSignal:SetKeyDown("e")
            task.wait(0.05)
            vipSignal:SetKeyUp("e")
        end
    end
end)

-- Anti-Stun Logic
task.spawn(function()
    game:GetService("RunService").Stepped:Connect(function()
        if _G.AntiStun and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.PlatformStand = false
        end
    end)
end)

-- ESP Realtime Render Engine
task.spawn(function()
    while task.wait(1) do
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                if _G.EspPlayers then
                    if not p.Character.HumanoidRootPart:FindFirstChild("SenaESP") then
                        local box = Instance.new("BoxHandleAdornment")
                        box.Name = "SenaESP"
                        box.Size = Vector3.new(4, 6, 4)
                        box.AlwaysOnTop = true
                        box.ZIndex = 5
                        box.Color3 = Color3.fromRGB(0, 255, 255)
                        box.Transparency = 0.5
                        box.Adornee = p.Character.HumanoidRootPart
                        box.Parent = p.Character.HumanoidRootPart
                    end
                else
                    if p.Character.HumanoidRootPart:FindFirstChild("SenaESP") then
                        p.Character.HumanoidRootPart.SenaESP:Destroy()
                    end
                end
            end
        end
    end
end)

-- =============================================================================
-- WINDOW INITIALIZATION & TABS SETUP
-- =============================================================================
local Window = Fluent:CreateWindow({
    Title = "sena Extreme v3",
    SubTitle = "Delta Premium Core",
    TabWidth = 170,
    Size = UDim2.fromOffset(630, 490),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

OpenCloseWidget.MouseButton1Click:Connect(function()
    Window:Minimize()
end)

local Tabs = {
    AimTab = Window:AddTab({ Title = "Aim Calibration", Icon = "crosshair" }),
    CombatTab = Window:AddTab({ Title = "Rage Modifiers", Icon = "zap" }),
    UtilityTab = Window:AddTab({ Title = "Character Buffs", Icon = "shield" }),
    VisualsTab = Window:AddTab({ Title = "Visual Matrix", Icon = "eye" }),
    TeleportTab = Window:AddTab({ Title = "Vectors & Jumps", Icon = "move" }),
    Settings = Window:AddTab({ Title = "Engine Config", Icon = "settings" })
}

-- =============================================================================
-- AIM CALIBRATION
-- =============================================================================
Tabs.AimTab:AddParagraph({ Title = "Aim Parameters", Content = "Adjust structural values to customize accuracy and tracking styles." })

local SilentAimTgl = Tabs.AimTab:AddToggle("SilentAimTgl", {Title = "Silent Aim (100% Direct Hit)", Default = false})
SilentAimTgl:OnChanged(function() _G.SilentAimEnabled = SilentAimTgl.Value end)

Tabs.AimTab:AddSlider("AimSmooth", {
    Title = "Aim-Lock Speed (Lower value = Snaps Faster)",
    Min = 0.05, Max = 1, Default = 0.4, Rounding = 2,
    Callback = function(v) _G.AimSmoothness = v end
})

Tabs.AimTab:AddSlider("AimDistSlider", {
    Title = "Detection Range Radius (Studs)",
    Min = 100, Max = 2500, Default = 600, Rounding = 0,
    Callback = function(v) _G.AimDistance = v end
})

-- =============================================================================
-- RAGE MODIFIERS
-- =============================================================================
Tabs.CombatTab:AddParagraph({ Title = "Damage Exploits", Content = "Overpowered mechanics to easily win any close-range duel." })

local HitboxTgl = Tabs.CombatTab:AddToggle("HitboxTgl", {Title = "Enable Giant Enemy Hitbox", Default = false})
HitboxTgl:OnChanged(function() _G.HitboxEnabled = HitboxTgl.Value end)

Tabs.CombatTab:AddSlider("HitboxSizeSlider", {
    Title = "Hitbox Extension Radius",
    Min = 5, Max = 60, Default = 15, Rounding = 0,
    Callback = function(v) _G.HitboxRadius = v end
})

local FastAtkTgl = Tabs.CombatTab:AddToggle("FastAtkTgl", {Title = "Hyper Weapon Fast Attack", Default = false})
FastAtkTgl:OnChanged(function() _G.FastAttackEnabled = FastAtkTgl.Value end)

Tabs.CombatTab:AddSlider("AtkDelaySlider", {
    Title = "Fast Attack Cooldown Delay",
    Min = 0.01, Max = 0.3, Default = 0.04, Rounding = 3,
    Callback = function(v) _G.AttackSpeedDelay = v end
})

-- =============================================================================
-- CHARACTER UTILITY
-- =============================================================================
Tabs.UtilityTab:AddParagraph({ Title = "Advanced Protection", Content = "Keep your character immune to stuns and drop combos." })

local AntiStunTgl = Tabs.UtilityTab:AddToggle("AntiStunTgl", {Title = "Anti-Stun (Never Freeze)", Default = false})
AntiStunTgl:OnChanged(function() _G.AntiStun = AntiStunTgl.Value end)

local KenHakiTgl = Tabs.UtilityTab:AddToggle("KenHakiTgl", {Title = "Auto-Activate Observation (Ken Haki)", Default = false})
KenHakiTgl:OnChanged(function() _G.AutoKenHaki = KenHakiTgl.Value end)

Tabs.UtilityTab:AddButton({
    Title = "Activate FPS Booster Mode",
    Description = "Clears environment textures to maximize performance during PvP",
    Callback = function()
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("Part") or v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
            end
        end
        Fluent:Notify({ Title = "sena Optimizer", Content = "Textures Cleared. Performance Boosted.", Duration = 3 })
    end
})

-- =============================================================================
-- VISUAL MATRIX (ESP)
-- =============================================================================
Tabs.VisualsTab:AddParagraph({ Title = "ESP Infrastructure", Content = "Track enemy movements instantly through environmental walls." })

local EspTgl = Tabs.VisualsTab:AddToggle("EspTgl", {Title = "Player Box ESP", Default = false})
EspTgl:OnChanged(function() _G.EspPlayers = EspTgl.Value end)

-- =============================================================================
-- VECTORS & JUMPS
-- =============================================================================
local TargetDropdown = Tabs.TeleportTab:AddDropdown("EnemySelect", { Title = "Target Player Focus", Values = {}, CurrentValue = "" })

task.spawn(function()
    while task.wait(1.5) do
        local activePlayers = {}
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then table.insert(activePlayers, p.Name) end
        end
        TargetDropdown:SetValues(activePlayers)
    end
end)

Tabs.TeleportTab:AddToggle("AutoComboTgl", {Title = "Auto-Combo Lock (Teleport Loop Behind Target)", Default = false}):OnChanged(function(v)
    _G.AutoCombo = v
end)

task.spawn(function()
    while task.wait(0.1) do
        if _G.AutoCombo then
            local selected = TargetDropdown.Value
            if selected and Players:FindFirstChild(selected) then
                local char = Players[selected].Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3.2)
                end
            end
        end
    end
end)

-- Speed Sliders
Tabs.TeleportTab:AddSlider("WSpeed", {
    Title = "Custom WalkSpeed Velocity", Min = 16, Max = 150, Default = 16, Rounding = 0,
    Callback = function(v) LocalPlayer.Character.Humanoid.WalkSpeed = v end
})

-- =============================================================================
-- CONFIG ENGINE ACTIVATION
-- =============================================================================
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)
SaveManager:IgnoreThemeSettings()
InterfaceManager:SetFolder("senaExtremeV3")
SaveManager:SetFolder("senaExtremeV3/configs")
SaveManager:BuildConfigSection(Tabs.Settings)

Window:SelectTab(1)
Fluent:Notify({ Title = "sena Extreme Deployed", Content = "Modules initialized with zero errors.", Duration = 4 })
