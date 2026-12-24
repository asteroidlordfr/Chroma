--[[

© Chroma, 2027
Yet another Universal script for Roblox.

Fully open-sourced, and free forever.
I don't really know if I plan on long term support for this project, but I review pull requests and would be glad to add some.

Enjoying the script? Star us on GitHub: github.com/asteroidlordfr/Chroma
                                        ^^ you can also read our source code, open pull requests, and issues.
Comments are placed as **DEV COMMENTS**, it is meant to explain parts of the code, credit contributors and other purposes.

--]]

repeat task.wait() until game:IsLoaded()
task.wait(0.3)

local queueteleport = queue_on_teleport
    or (syn and syn.queue_on_teleport)
    or (fluxus and fluxus.queue_on_teleport)

local Library = loadstring(game:HttpGet('https://raw.githubusercontent.com/asteroidlordfr/Chroma/main/Source/Library.lua'))()
local MODULE_BASE = "https://raw.githubusercontent.com/asteroidlordfr/Chroma/main/Source/Modules/"

local function loadModule(moduleName)
    local url = MODULE_BASE .. moduleName .. ".lua"
    local success, result = pcall(function()
        return game:HttpGet(url)
    end)
    if not success or not result then
        warn("[Chroma] fetch failed on ", moduleName, result)
        return nil
    end
    if result:find("getCharacter", 1, true) then
        warn("[Chroma] warning, fetchedd", moduleName, "still contains getCharacter")
    end
    local func = loadstring(result)
    if not func then
        warn("[Chroma] loadstring failed!!", moduleName)
        return nil
    end
    local ok, module = pcall(func)
    if ok then
        return module
    end
    warn("[Chroma] module exec failed for ", moduleName, module)
    return nil
end

local Core = {
    Library = Library,
    Players = game:GetService("Players"),
    LocalPlayer = game:GetService("Players").LocalPlayer,
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    VirtualUser = game:GetService("VirtualUser"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    MarketplaceService = game:GetService("MarketplaceService"),
    TextChatService = game:GetService("TextChatService"),
    Camera = workspace.CurrentCamera,
    workspace = workspace,
    game = game,
}

Core.Character = Core.LocalPlayer.Character or Core.LocalPlayer.CharacterAdded:Wait()
Core.Humanoid = Core.Character:WaitForChild("Humanoid")
Core.Utils = {}

function Core.Utils.getCharacter()
    return Core.LocalPlayer.Character or Core.LocalPlayer.CharacterAdded:Wait()
end

function Core.Utils.getRootPart(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
end

function Core.Utils.hasCharacter()
    local char = Core.LocalPlayer.Character
    return char and char.Parent ~= nil
end

local Modules = {
    Movement = loadModule("Movement"),
    Visuals = loadModule("Visuals"),
    Client = loadModule("Client"),
    Animations = loadModule("Animations"),
    Combat = loadModule("Combat"),
    Game = loadModule("Games"),
    OP = loadModule("OP"),
    Script = loadModule("Script"),
}

local ModuleOrder = {
    "Movement",
    "Visuals",
    "Client",
    "Animations",
    "Combat",
    "Game",
    "OP",
    "Script"
}

local Window = Library:CreateWindow({
   Name = "🟢 Chroma",
   LoadingTitle = "An open-sourced Roblox universal script.",
   LoadingSubtitle = "Licensed under GPLv3",
   Theme = "Ocean",
   ConfigurationSaving = {Enabled = true, FolderName = "ChromaConfigs", FileName = "Chroma"},
   KeySystem = false,
})

for _, name in ipairs(ModuleOrder) do
    local module = Modules[name]
    if module and type(module) == "table" and module.Initialize then
        local ok, err = pcall(module.Initialize, Core, Window)
        if not ok then
            warn("[Chroma] module failed is ", name, err)
        end
    end
end

if queueteleport then
    queueteleport([[loadstring(game:HttpGet('https://raw.githubusercontent.com/asteroidlordfr/Chroma/refs/heads/main/Source/Chroma.lua'))()]])
end
