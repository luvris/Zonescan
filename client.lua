-- =============================================
--   ZoneScan v1.0
--   Made by 
-- =============================================

local RADIUS = 15.0

local circlePos = nil
local circleExpire = 0

local function drawCircle(x, y, z, r, g, b, a)
    DrawMarker(1, x, y, z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
        RADIUS * 2, RADIUS * 2, 0.5,
        r, g, b, a,
        false, false, 2, false, nil, nil, false)
end

print('[ZoneScan] v1.0 | Made by ')

RegisterKeyMapping('redcircle', 'ZoneScan - Drop circle at position', 'keyboard', 'F6')

RegisterCommand('redcircle', function()
    local pPed = PlayerPedId()
    local coords = GetEntityCoords(pPed)
    circlePos = coords
    circleExpire = GetGameTimer() + 3000

    local badges = {}
    local myId = PlayerId()

    local myBadge = GetPlayerName(myId):match("(%d%d%d) %[PD%]")
    if myBadge then
        table.insert(badges, myBadge)
    end

    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= myId then
            local targetPed = GetPlayerPed(playerId)
            local targetCoords = GetEntityCoords(targetPed)
            local dist = #(coords - targetCoords)

            if dist <= RADIUS then
                local badgeNumber = GetPlayerName(playerId):match("(%d%d%d) %[PD%]")
                if badgeNumber then
                    table.insert(badges, badgeNumber)
                end
            end
        end
        if #badges >= 6 then break end
    end

    if #badges > 0 then
        local text = "by " .. table.concat(badges, " ")
        print('[ZoneScan] Found: ' .. text)
        SetNuiFocus(true, false)
        SendNUIMessage({ type = 'SET_CLIPBOARD', payload = text })
        print('[ZoneScan] Copied!')
    else
        print('[ZoneScan] No players found in radius')
    end
end, false)

RegisterNUICallback('clipboardDone', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if circlePos and GetGameTimer() < circleExpire then
            drawCircle(circlePos.x, circlePos.y, circlePos.z, 255, 0, 0, 200)
        else
            circlePos = nil
            Citizen.Wait(500)
        end
    end
end)
