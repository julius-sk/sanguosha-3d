
local linyuan = fk.CreateSkill{
  name = "ofl__linyuan",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["ofl__linyuan"] = "临渊",
  [":ofl__linyuan"] = "觉醒技，回合结束时，若你本回合造成的伤害不大于1，你入魔；若你本回合造成的伤害大于体力上限，你化神。",
}

linyuan:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(linyuan.name) and
      player:usedSkillTimes(linyuan.name, Player.HistoryGame) == 0 then
      local n = 0
      player.room.logic:getActualDamageEvents(1, function (e)
        if e.data.from == player then
          n = n + e.data.damage
        end
        return n > player.maxHp
      end, Player.HistoryTurn)
      return n <= 1 or n > player.maxHp
    end
  end,
  can_wake = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    player.room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player then
        n = n + e.data.damage
      end
      return n > 1
    end, Player.HistoryTurn)
    if n <= 1 then -- 入魔
      if player.general == "ofl__godsunce" then
        player.general = "ofl_dle__godsunce"
        room:broadcastProperty(player, "general")
      end
      if player.deputyGeneral == "ofl__godsunce" then
        player.deputyGeneral = "ofl_dle__godsunce"
        room:broadcastProperty(player, "deputyGeneral")
      end
      room:handleAddLoseSkills(player, "-ofl__xiaoyang|-ofl__linyuan|ofl__kuangfei|ofl__aodou|ofl__bifengs")
    else
      if player.general == "ofl__godsunce" then
        player.general = "ofl_le__godsunce"
        room:broadcastProperty(player, "general")
      end
      if player.deputyGeneral == "ofl__godsunce" then
        player.deputyGeneral = "ofl_le__godsunce"
        room:broadcastProperty(player, "deputyGeneral")
      end
      room:handleAddLoseSkills(player, "-ofl__xiaoyang|-ofl__linyuan|ofl__fuqing|ofl__chengrui")
    end
  end,
})

return linyuan
