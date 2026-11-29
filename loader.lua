-- ClipperHub Loader | https://clipperhub-loader.vercel.app/loader.lua
local CONFIG = {
    name = "ClipperHub",
    notify = true,
    icon = "rbxassetid://139596267825162",
}

-- Script disajikan langsung dari Vercel (tanpa cache raw.githubusercontent.com)
local BASE_URL = "https://clipperhub-loader.vercel.app"

local games = {
    {
        gameId = 10766620257,
        name = "Bike For Egg",
        script = BASE_URL .. "/script/BikeForEgg",
    },
    {
        gameId = 10769776100,
        name = "Steal An Entity Egg!",
        script = BASE_URL .. "/script/StealAnEggEntity",
    },
    {
        gameId = 10766972131,
        name = "Throw For Animals",
        script = BASE_URL .. "/script/ThrowForAnimals",
    },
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

local function succeed(name, id)
    local message = ("%s dimuat (PlaceId %s)."):format(name, id)
    print(("[%s] %s"):format(CONFIG.name, message))
    notify(CONFIG.name, message)
end

local function normalizeUrl(url)
    return (url:gsub("^https://github%.com/([^/]+)/([^/]+)/blob/", "https://raw.githubusercontent.com/%1/%2/"))
end

local function fetch(url)
    local ok, body = pcall(function()
        if type(request) == "function" then
            local response = request({ Url = url, Method = "GET" })
            if type(response) == "table" then
                return response.Body
            end
            return response
        end

        if type(syn) == "table" and type(syn.request) == "function" then
            local response = syn.request({ Url = url, Method = "GET" })
            if type(response) == "table" then
                return response.Body
            end
            return response
        end

        if type(httpget) == "function" then
            return httpget(url)
        end

        return game:HttpGet(url)
    end)

    if not ok or type(body) ~= "string" then
        return nil, tostring(body)
    end

    return body
end

local function findGame(gameId)
    for _, entry in ipairs(games) do
        if entry.gameId == gameId then
            return entry
        end
    end

    return nil
end

local placeId = game.PlaceId
local entry = findGame(game.GameId)

if not entry then
    fail(("Game ini tidak support. GameId: %s"):format(tostring(game.GameId)))
    return
end

if type(entry.script) ~= "string" or entry.script == "" then
    fail(("Link script '%s' belum diisi."):format(entry.name))
    return
end

local source, fetchError = fetch(normalizeUrl(entry.script))
if not source then
    fail(("Gagal ambil script: %s"):format(tostring(fetchError)))
    return
end

local fn, compileError = loadstring(source, ("@%s/%s"):format(CONFIG.name, tostring(placeId)))
if not fn then
    fail(("Gagal compile script: %s"):format(tostring(compileError)))
    return
end

local ok, runError = pcall(fn)
if not ok then
    fail(("Script '%s' error: %s"):format(entry.name, tostring(runError)))
    return
end

succeed(entry.name, placeId)
