local addonFrame = CreateFrame("Frame")
local recentAnnouncements = {}
local DUPLICATE_WINDOW_SECONDS = 10

local function IsInPartyOnly()
  return GetNumPartyMembers() > 0 and GetNumRaidMembers() == 0
end

local function AnnounceOnce(eventKey, text)
  local now = GetTime()
  local lastAnnouncedAt = recentAnnouncements[eventKey]
  if lastAnnouncedAt and (now - lastAnnouncedAt) < DUPLICATE_WINDOW_SECONDS then
    return
  end

  recentAnnouncements[eventKey] = now
  SendChatMessage(text, "PARTY")
end

local function HandleSystemMessage(message)
  if type(message) ~= "string" then
    return
  end

  if not IsInPartyOnly() then
    return
  end

  local dungeonName = string.match(message, "^(.+) has been reset%.$")
  if dungeonName then
    AnnounceOnce("reset|" .. dungeonName, "Dungeon reset: " .. dungeonName)
    return
  end

  dungeonName = string.match(message, "^Cannot reset (.+)%.%s+There are players still inside the instance%.$")
  if dungeonName then
    AnnounceOnce(
      "reset_failed_inside|" .. dungeonName,
      "Cannot reset " .. dungeonName .. ". There are players still inside the instance."
    )
  end
end

addonFrame:RegisterEvent("CHAT_MSG_SYSTEM")
addonFrame:SetScript("OnEvent", function()
  HandleSystemMessage(arg1)
end)
