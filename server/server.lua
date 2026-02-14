local QBCore = exports['qb-core']:GetCoreObject()
local botToken = ""
local defaultAvatar = "https://cdn.discordapp.com/embed/avatars/0.png"

local function GetDiscordInfo(src, discordId, callback)
    if botToken == nil or botToken == "" then
        callback({
            username = GetPlayerName(src) or "Unknown",
            displayName = GetPlayerName(src) or "Unknown",
            avatarUrl = defaultAvatar
        })
        return
    end

    local cleanDiscordId = discordId:gsub("discord:", "")
    local endpoint = ("https://discord.com/api/v10/users/%s"):format(cleanDiscordId)

    PerformHttpRequest(endpoint, function(statusCode, data, headers)
        local result = {
            username = GetPlayerName(src) or "Unknown",
            displayName = GetPlayerName(src) or "Unknown",
            avatarUrl = defaultAvatar
        }

        if statusCode == 200 and data and #data > 0 then
            local jsonData = json.decode(data)
            if jsonData and jsonData.id then
                result.username = jsonData.username or result.username
                result.displayName = jsonData.username or result.username
                if jsonData.avatar then
                    result.avatarUrl = string.format("https://cdn.discordapp.com/avatars/%s/%s.png", jsonData.id, jsonData.avatar)
                end
            end
        end
        callback(result)
    end, 'GET', '', {
        ["Authorization"] = "Bot " .. botToken
    })
end

local function UpdatePlayerDiscordMetadata(src)
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local discordId = nil
    local identifiers = GetPlayerIdentifiers(src)
    for _, id in ipairs(identifiers) do
        if id:find("discord:") then
            discordId = id
            break
        end
    end

    if discordId then
        GetDiscordInfo(src, discordId, function(info)
            Player.Functions.SetMetaData("discord", {
                name = info.username,
                displayName = info.displayName,
                avatar = info.avatarUrl
            })
        end)
    else
        Player.Functions.SetMetaData("discord", {
            name = GetPlayerName(src),
            displayName = GetPlayerName(src),
            avatar = defaultAvatar
        })
    end
end

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local src = source
    UpdatePlayerDiscordMetadata(src)
end)

RegisterNetEvent('Stw-FightHud:server:requestUpdate', function()
    local src = source
    UpdatePlayerDiscordMetadata(src)
end)
