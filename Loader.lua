-- OptixHub · main
local ROOT = "https://raw.githubusercontent.com/lllA1exlll2/Optix-hub/main/"
local games = {
    -- Укажите GameId и/или список PlaceId. Если заданы оба, должны совпасть оба.
    { gameId = 10771680162, places = { 91652462379782 }, file = "Games/CanYouPassADrivingTest.lua" },
    -- Проверка только по gameId: обфускатор портит большие PlaceId (scientific notation).
    { gameId = 10112019404, places = {}, file = "Games/Killstreak.lua" },
    { gameId = 10773416193, places = { 78884249003161 }, file = "Games/VoxelWars.lua" },
    { gameId = 10774649708, places = {}, file = "Games/ChopTreeGrowEgg.lua" },
    { gameId = 0, places = {}, file = "Games/ExampleGame.lua" },
}

local function notify(message)
    for _ = 1, 4 do
        if pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "OptixHub", Text = message, Duration = 5,
            })
        end) then return end
        task.wait(0.5)
    end
    warn("OptixHub: " .. message)
end

local ok, env = pcall(function() return getgenv() end)
if not ok or type(env) ~= "table" then env = _G end
local previous = env.OptixHub
if previous then
    if previous.loading then return end
    if previous.Window and not previous.Window.unloaded then
        previous.Window:Show()
        return
    end
    if previous.Close then previous.Close() end
end

env.HubVerified = false
env.OptixHub = { loading = true }
if not game:IsLoaded() then game.Loaded:Wait() end

local path
for _, route in ipairs(games) do
    local byGame = route.gameId > 0
    local byPlace = #route.places > 0
    if (byGame or byPlace)
        and (not byGame or game.GameId == route.gameId)
        and (not byPlace or (game.PlaceId > 0 and table.find(route.places, game.PlaceId))) then
        path = route.file
        break
    end
end
if not path then
    env.OptixHub = nil
    notify("Эта игра пока не поддерживается!")
    return
end

local function loadModule(file)
    local url = ROOT .. file
    return loadstring(game:HttpGet(url))()
end

local stage = "Theme.lua"
local loaded, failure = pcall(function()
    local Theme = loadModule(stage)
    Theme.loading = true
    env.OptixHub = Theme
    -- Проверка идёт параллельно с загрузкой меню. До ответа доступен только Free.
    task.spawn(Theme.RestoreKey)
    stage = path
    local start = loadModule(path)
    start(Theme)
    Theme.loading = false
end)
if not loaded then
    if env.OptixHub.Close then pcall(env.OptixHub.Close) end
    env.OptixHub = nil
    env.HubVerified = false
    warn("OptixHub: " .. tostring(failure))
    notify("Не удалось открыть меню. Проверьте подключение и " .. stage)
end
