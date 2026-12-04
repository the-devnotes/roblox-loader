-- ClipperHub Loader | https://clipperhub-loader.vercel.app/loader.lua

local CONFIG = {
    name = "ClipperHub",
    notify = true,
    icon = "rbxassetid://139596267825162",
}

local BASE_URL = "https://clipperhub-loader.vercel.app"

local GAMES = {
    { gameId = 10766620257, name = "Bike For Egg",           script = BASE_URL .. "/script/BikeForEgg" },
    { gameId = 10769776100, name = "Steal An Entity Egg!",   script = BASE_URL .. "/script/StealAnEggEntity" },
    { gameId = 10766972131, name = "Throw For Animals",      script = BASE_URL .. "/script/ThrowForAnimals" },
    { gameId = 10776408857, name = "Steal with Spider Arms", script = BASE_URL .. "/script/SWSA" },
    { gameId = 10776692342, name = "Snipe For Animals",      script = BASE_URL .. "/script/SFA" },
}

local function notify(title, message)
    if not CONFIG.notify then return end
    pcall(function()
        local payload = {
            Title = title,
            Text = message,
            Duration = 5,
        }
        if CONFIG.icon ~= "" then
            payload.Icon = CONFIG.icon
        end
        game:GetService("StarterGui"):SetCore("SendNotification", payload)
    end)
end

local function fail(message)
    warn(("[%s] %s"):format(CONFIG.name, message))
    notify(CONFIG.name .. " - Gagal", message)
end

local function succeed(name, placeId)
    local message = ("%s dimuat (PlaceId %s)."):format(name, placeId)
    print(("[%s] %s"):format(CONFIG.name, message))
    notify(CONFIG.name, message)
end

-- Executor HTTP APIs return either a response table or a raw string.
local function responseBody(response)
    if type(response) == "table" then
        return response.Body
    end
    return response
end

local function fetch(url)
    local ok, body = pcall(function()
        if type(request) == "function" then
            return responseBody(request({ Url = url, Method = "GET" }))
        end
        if type(syn) == "table" and type(syn.request) == "function" then
            return responseBody(syn.request({ Url = url, Method = "GET" }))
        end
        if type(httpget) == "function" then
            return httpget(url)
        end
        return game:HttpGet(url)
    end)

    if ok and type(body) == "string" then
        return body
    end
    return nil, tostring(body)
end

local function findGame(gameId)
    for _, entry in ipairs(GAMES) do
        if entry.gameId == gameId then
            return entry
        end
    end
end

local function main()
    local placeId = game.PlaceId
    local gameId = game.GameId

    local entry = findGame(gameId)
    if not entry then
        fail(("Game ini tidak support. GameId: %s"):format(tostring(gameId)))
        return
    end

    if type(entry.script) ~= "string" or entry.script == "" then
        fail(("Link script '%s' belum diisi."):format(entry.name))
        return
    end

    local source, fetchError = fetch(entry.script)
    if not source then
        fail(("Gagal ambil script: %s"):format(tostring(fetchError)))
        return
    end

    local chunkName = ("@%s/%s"):format(CONFIG.name, tostring(placeId))
    local runner, compileError = loadstring(source, chunkName)
    if not runner then
        fail(("Gagal compile script: %s"):format(tostring(compileError)))
        return
    end

    local ok, runError = pcall(runner)
    if not ok then
        fail(("Script '%s' error: %s"):format(entry.name, tostring(runError)))
        return
    end

    succeed(entry.name, placeId)
end

main()
