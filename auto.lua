--================ SERVICES ================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

--================ REMOTES =================
local catchRemote   = Remotes:WaitForChild("Fart_Caught")
local shopRemote    = Remotes:WaitForChild("Fart_ShopRequest")
local consumeRemote = Remotes:WaitForChild("Mutation_ConsumeFood")
local buyRemote     = Remotes:WaitForChild("FoodShop_BuyCash")

--================ STATE ===================
local autoFarmRunning = false
local autoEatRunning  = false
local autoBuyRunning  = false

local catchDelay = 0.03
local sellDelay  = 10
local eatDelay   = 0.5

local totalSlots    = 9
local repeatPerSlot = 5
local buyDelay      = 0.25

local foodsToEat = {
    "Beans","Burrito","Cheese","Chicken",
    "Donut","Pizza","Pretzel","Taco","Tomato"
}

--================ HELPERS =================
local function getBackpackItems()
    local backpack = Player:FindFirstChild("Backpack")
    if not backpack then return {} end

    local items = {}
    for _, item in ipairs(backpack:GetChildren()) do
        table.insert(items, item.Name)
    end
    return items
end

--================ LOOPS ===================
-- Auto Catch
task.spawn(function()
    while true do
        if autoFarmRunning then
            pcall(function()
                catchRemote:FireServer(1e90)
            end)
            task.wait(catchDelay)
        else
            task.wait(0.1)
        end
    end
end)

-- Auto Sell
task.spawn(function()
    while true do
        if autoFarmRunning then
            pcall(function()
                shopRemote:InvokeServer("sellAll")
            end)
            task.wait(sellDelay)
        else
            task.wait(0.5)
        end
    end
end)

-- Auto Eat Food
task.spawn(function()
    while true do
        if autoEatRunning then
            local backpackItems = getBackpackItems()
            for _, food in ipairs(foodsToEat) do
                for _, itemName in ipairs(backpackItems) do
                    if food == itemName then
                        pcall(function()
                            consumeRemote:FireServer(food)
                        end)
                        task.wait(eatDelay)
                    end
                end
            end
            task.wait(0.5)
        else
            task.wait(0.5)
        end
    end
end)

-- Auto Buy Food
task.spawn(function()
    while true do
        if autoBuyRunning then
            for slotIndex = 1, totalSlots do
                for i = 1, repeatPerSlot do
                    if not autoBuyRunning then break end
                    pcall(function()
                        buyRemote:InvokeServer(slotIndex)
                    end)
                    task.wait(buyDelay)
                end
            end
        else
            task.wait(0.5)
        end
    end
end)

--================ FLUENT LOAD =============
local Fluent = loadstring(game:HttpGet(
    "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"
))()

local SaveManager = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/SaveManager.lua"
))()

local InterfaceManager = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/Addons/InterfaceManager.lua"
))()

--================ WINDOW ==================
local Window = Fluent:CreateWindow({
    Title = "Fluent " .. Fluent.Version,
    SubTitle = "Auto Farm Hub",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    Main = Window:AddTab({ Title = "Main" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

--================ NOTIFY ==================
Fluent:Notify({
    Title = "Notification",
    Content = "Script Loaded Successfully",
    SubContent = "Auto Farm / Eat / Buy Ready",
    Duration = 5
})

--================ MAIN UI =================
Tabs.Main:AddToggle("AutoFarm", {
    Title = "Auto Catch + Auto Sell",
    Default = false,
    Callback = function(v)
        autoFarmRunning = v
    end
})

Tabs.Main:AddToggle("AutoEat", {
    Title = "Auto Eat Food (Mutation)",
    Default = false,
    Callback = function(v)
        autoEatRunning = v
    end
})

Tabs.Main:AddToggle("AutoBuy", {
    Title = "Auto Buy Food (Cash Shop)",
    Default = false,
    Callback = function(v)
        autoBuyRunning = v
    end
})

Tabs.Main:AddSlider("CatchDelay", {
    Title = "Catch Delay",
    Min = 0.01,
    Max = 0.2,
    Default = catchDelay,
    Rounding = 2,
    Callback = function(v) catchDelay = v end
})

Tabs.Main:AddSlider("SellDelay", {
    Title = "Sell Delay (sec)",
    Min = 3,
    Max = 30,
    Default = sellDelay,
    Rounding = 0,
    Callback = function(v) sellDelay = v end
})

Tabs.Main:AddSlider("EatDelay", {
    Title = "Eat Delay",
    Min = 0.1,
    Max = 2,
    Default = eatDelay,
    Rounding = 1,
    Callback = function(v) eatDelay = v end
})

Tabs.Main:AddSlider("BuyDelay", {
    Title = "Buy Delay",
    Min = 0.1,
    Max = 1,
    Default = buyDelay,
    Rounding = 2,
    Callback = function(v) buyDelay = v end
})

--================ SETTINGS =================
SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)

SaveManager:IgnoreThemeSettings()
InterfaceManager:SetFolder("FluentScriptHub")
SaveManager:SetFolder("FluentScriptHub/AutoFarm")

InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

SaveManager:LoadAutoloadConfig()