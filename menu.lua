-- ═══════════════════════════════════════════════════════════════
-- MENU RAYFIELD MM2 - SCRIPT COMPLET
-- ═══════════════════════════════════════════════════════════════

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "MM2 Script Menu",
    LoadingTitle = "Chargement du menu...",
    LoadingSubtitle = "by DeepSeek",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MM2Script",
        FileName = "Config"
    },
    KeySystem = false,
})

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ═══════════════════════════════════════════════════════════════
-- ONGLET : MURDER MYSTERY 2 (INFOS)
-- ═══════════════════════════════════════════════════════════════
local InfoTab = Window:CreateTab("🔪 Infos MM2", nil)

local RoleLabel = InfoTab:CreateLabel("Rôle : En attente...")
local MurdererLabel = InfoTab:CreateLabel("Murderer : Aucun")
local SheriffLabel = InfoTab:CreateLabel("Sheriff : Aucun")
local TimerLabel = InfoTab:CreateLabel("Temps : 0s")

-- Mise à jour des infos
task.spawn(function()
    while task.wait(1) do
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local role = "Innocent"
        if backpack then
            if backpack:FindFirstChild("Knife") then
                role = "Murderer 🔪"
            elseif backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver") then
                role = "Sheriff 🔫"
            end
        end
        if LocalPlayer.Character then
            local char = LocalPlayer.Character
            if char:FindFirstChild("Knife") then role = "Murderer 🔪"
            elseif char:FindFirstChild("Gun") then role = "Sheriff 🔫" end
        end
        pcall(function() RoleLabel:Set("Rôle : " .. role) end)

        local murderer, sheriff = "Aucun", "Aucun"
        for _, plr in pairs(Players:GetPlayers()) do
            local bp = plr:FindFirstChild("Backpack")
            if bp then
                if bp:FindFirstChild("Knife") then murderer = plr.Name end
                if bp:FindFirstChild("Gun") then sheriff = plr.Name end
            end
            if plr.Character then
                if plr.Character:FindFirstChild("Knife") then murderer = plr.Name end
                if plr.Character:FindFirstChild("Gun") then sheriff = plr.Name end
            end
        end
        pcall(function()
            MurdererLabel:Set("Murderer : " .. murderer)
            SheriffLabel:Set("Sheriff : " .. sheriff)
        end)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- ONGLET : GAMEPLAY
-- ═══════════════════════════════════════════════════════════════
local GameplayTab = Window:CreateTab("🎮 Gameplay", nil)

-- WalkSpeed
local speedConnection = nil
GameplayTab:CreateSlider({
    Name = "Vitesse (WalkSpeed)",
    Range = {16, 200},
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(value)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = value
        end
    end,
})

-- JumpPower
GameplayTab:CreateSlider({
    Name = "Saut (JumpPower)",
    Range = {50, 300},
    Increment = 1,
    Suffix = " power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(value)
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = value
            LocalPlayer.Character.Humanoid.UseJumpPower = true
        end
    end,
})

-- Inf Jump
local infJump = false
GameplayTab:CreateToggle({
    Name = "Saut Infini",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(value) infJump = value end,
})

local UIS = game:GetService("UserInputService")
UIS.JumpRequest:Connect(function()
    if infJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Noclip
local noclip = false
GameplayTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(value) noclip = value end,
})

RunService.Stepped:Connect(function()
    if noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- Fly
local flying = false
local flyConnection = nil
local flySpeed = 50
GameplayTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(value)
        flying = value
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if flying then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlyBV"
            bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
            flyConnection = RunService.RenderStepped:Connect(function()
                local cam = Workspace.CurrentCamera
                local move = Vector3.zero
                if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
                local bv2 = hrp:FindFirstChild("FlyBV")
                if bv2 then bv2.Velocity = move * flySpeed end
            end)
        else
            if flyConnection then flyConnection:Disconnect() end
            local bv = hrp:FindFirstChild("FlyBV")
            if bv then bv:Destroy() end
        end
    end,
})

-- Fullbright
local fullbright = false
GameplayTab:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Flag = "Fullbright",
    Callback = function(value)
        fullbright = value
        local lighting = game:GetService("Lighting")
        if fullbright then
            lighting.Brightness = 2
            lighting.ClockTime = 12
            lighting.FogEnd = 100000
            lighting.GlobalShadows = false
        else
            lighting.Brightness = 1
            lighting.GlobalShadows = true
        end
    end,
})

-- ESP Joueurs
local espEnabled = false
local espObjects = {}
GameplayTab:CreateToggle({
    Name = "ESP Joueurs",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(value)
        espEnabled = value
        if not value then
            for _, obj in pairs(espObjects) do
                if obj.highlight then obj.highlight:Destroy() end
                if obj.billboard then obj.billboard:Destroy() end
            end
            espObjects = {}
        end
    end,
})

task.spawn(function()
    while task.wait(0.5) do
        if espEnabled then
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    if not espObjects[plr] then
                        local hl = Instance.new("Highlight")
                        hl.FillColor = Color3.fromRGB(255, 0, 0)
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.Parent = plr.Character

                        local bb = Instance.new("BillboardGui")
                        bb.Size = UDim2.new(0, 100, 0, 30)
                        bb.StudsOffset = Vector3.new(0, 3, 0)
                        bb.AlwaysOnTop = true
                        bb.Parent = plr.Character:FindFirstChild("Head")
                        local txt = Instance.new("TextLabel")
                        txt.Size = UDim2.new(1,0,1,0)
                        txt.BackgroundTransparency = 1
                        txt.Text = plr.Name
                        txt.TextColor3 = Color3.new(1,1,1)
                        txt.TextStrokeTransparency = 0
                        txt.Parent = bb
                        espObjects[plr] = {highlight = hl, billboard = bb}
                    end
                end
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- ONGLET : COINS / ITEMS
-- ═══════════════════════════════════════════════════════════════
local CoinsTab = Window:CreateTab("💰 Coins / Items", nil)

CoinsTab:CreateLabel("Anti-AFK pour farmer les coins")

local antiAFK = false
CoinsTab:CreateToggle({
    Name = "Anti-AFK",
    CurrentValue = false,
    Flag = "AntiAFK",
    Callback = function(value) antiAFK = value end,
})

task.spawn(function()
    while task.wait(60) do
        if antiAFK then
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end
    end
end)

CoinsTab:CreateButton({
    Name = "Auto-Collect Coins (si présent)",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "Coin" and obj:IsA("BasePart") then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = obj.CFrame
                    task.wait(0.1)
                end
            end
        end
    end,
})

CoinsTab:CreateButton({
    Name = "Rejoindre le lobby (shop)",
    Callback = function()
        pcall(function()
            local gui = LocalPlayer.PlayerGui
            if gui:FindFirstChild("ShopGui") then
                gui.ShopGui.Enabled = true
            end
        end)
    end,
})

-- ═══════════════════════════════════════════════════════════════
-- ONGLET : TELEPORTS
-- ═══════════════════════════════════════════════════════════════
local TPTab = Window:CreateTab("📍 Téléports", nil)
local selectedPlayer = nil

local playerDropdown = TPTab:CreateDropdown({
    Name = "Choisir un joueur",
    Options = {},
    Flag = "TPPlayer",
    Callback = function(option)
        selectedPlayer = option
    end,
})

TPTab:CreateButton({
    Name = "Téléport vers le joueur",
    Callback = function()
        if selectedPlayer then
            local plr = Players:FindFirstChild(selectedPlayer)
            if plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame =
                    plr.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            end
        end
    end,
})

-- Refresh dropdown
task.spawn(function()
    while task.wait(3) do
        local names = {}
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then table.insert(names, plr.Name) end
        end
        pcall(function() playerDropdown:Refresh(names) end)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- ONGLET : MISC
-- ═══════════════════════════════════════════════════════════════
local MiscTab = Window:CreateTab("⚙️ Divers", nil)

MiscTab:CreateButton({
    Name = "Reset personnage",
    Callback = function()
        if LocalPlayer.Character then
            LocalPlayer.Character:BreakJoints()
        end
    end,
})

MiscTab:CreateButton({
    Name = "Réinitialiser la caméra",
    Callback = function()
        Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            Workspace.CurrentCamera.CameraSubject = LocalPlayer.Character.Humanoid
        end
    end,
})

MiscTab:CreateButton({
    Name = "Copier le nom du serveur (jobId)",
    Callback = function()
        local jobId = game.JobId
        setclipboard(jobId)
        Rayfield:Notify({
            Title = "Serveur",
            Content = "JobId copié : " .. jobId,
            Duration = 3,
        })
    end,
})

MiscTab:CreateButton({
    Name = "Déconnexion",
    Callback = function()
        LocalPlayer:Kick("Déconnecté via le menu")
    end,
})

MiscTab:CreateLabel("Crédits : DeepSeek Menu")

-- Fin
Rayfield:Notify({
    Title = "Menu chargé ✅",
    Content = "Toutes les fonctionnalités sont prêtes.",
    Duration = 4,
})
