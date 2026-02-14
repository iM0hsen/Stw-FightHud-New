local QBCore = exports['qb-core']:GetCoreObject()
local display = false

local function SetDisplay(value)
    display = value
    SendNUIMessage({ action = 'display', value = value })
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    SetDisplay(true)
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    SetDisplay(false)
end)

CreateThread(function()
    Wait(1000)
    if LocalPlayer.state.isLoggedIn then
        SetDisplay(true)
    end
    
    while true do
        Wait(500)
        if display then
            local ped = PlayerPedId()
            DisplayRadar(false)

            local PlayerData = QBCore.Functions.GetPlayerData()
            if PlayerData and PlayerData.metadata then
                local health = GetEntityHealth(ped) - 100
                if health < 0 then health = 0 end

                local armor = GetPedArmour(ped)
                
                local serverId = GetPlayerServerId(PlayerId())
                local name = "Unknown"
                if PlayerData.metadata.discord and PlayerData.metadata.discord.displayName then
                    name = PlayerData.metadata.discord.displayName
                else
                    name = GetPlayerName(PlayerId())
                end
                
                local avatar = "https://cdn.discordapp.com/embed/avatars/0.png"
                if PlayerData.metadata.discord and PlayerData.metadata.discord.avatar then
                    avatar = PlayerData.metadata.discord.avatar
                end

                local weaponHash = GetSelectedPedWeapon(ped)
                local hasWeapon = IsPedArmed(ped, 4) and weaponHash and weaponHash ~= `WEAPON_UNARMED`
                local clip, reserve, weaponName = 0, 0, nil
                
                if hasWeapon then
                    local total = GetAmmoInPedWeapon(ped, weaponHash) or 0
                    local _, clipCount = GetAmmoInClip(ped, weaponHash)
                    clip = clipCount or 0
                    reserve = total - clip
                    if reserve < 0 then reserve = 0 end
                    
                    local weaponData = QBCore.Shared.Weapons[weaponHash]
                    if weaponData then
                        weaponName = weaponData.name
                    end
                end

                SendNUIMessage({
                    action = "updateStatus",
                    name = name,
                    id = serverId,
                    health = health,
                    armor = armor,
                    avatar = avatar,
                    hasWeapon = hasWeapon,
                    clip = clip,
                    reserve = reserve,
                    weaponName = weaponName
                })
            end
        end
    end
end)
