
---@param room AbstractRoom
---@param player Player
---@param friend string
---@return boolean
local function LinjiangFriend(room, player, friend)
  return (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode")) and
    table.find(room.alive_players, function (p)
      return p.role == player.role and (p.general:endsWith(friend) or p.deputyGeneral:endsWith(friend))
    end) ~= nil
end

local linjiang = fk.CreateSkill {
  name = "wangjun__linjiang",
  dynamic_desc = function(self, player)
    if not LinjiangFriend(Fk:currentRoom(), player, "battlefield__yanghu") then
      return "dummyskill"
    end
  end,
}

Fk:loadTranslationTable{
  ["wangjun__linjiang"] = "临疆",
  [":wangjun__linjiang"] = "锁定技，若友方疆羊祜在场，你〖乘流〗中的X的数值改为“你选择一个数字”。",
}

linjiang:addEffect("targetmod", {
})

return linjiang
