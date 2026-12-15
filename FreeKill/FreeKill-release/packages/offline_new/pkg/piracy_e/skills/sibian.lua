local sibian = fk.CreateSkill{
  name = "ofl__sibian",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["ofl__sibian"] = "俟变",
  [":ofl__sibian"] = "觉醒技，回合开始时，若你的体力值为奇数且“神格”多于“魔心”，你化神；若你的体力值为偶数且“魔心”多于“神格”，你入魔。",
}

sibian:addEffect(fk.TurnStart, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(sibian.name) and
      player:usedSkillTimes(sibian.name, Player.HistoryGame) == 0 then
      if player.hp % 2 > 0 then
        return player:getMark("@ofl__shenge") > player:getMark("@ofl__moxin")
      else
        return player:getMark("@ofl__shenge") < player:getMark("@ofl__moxin")
      end
    end
  end,
  can_wake = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@ofl__shenge") > player:getMark("@ofl__moxin") then
      if player.general == "ofl__godsunquan" then
        player.general = "ofl_le__godsunquan"
        room:broadcastProperty(player, "general")
      end
      if player.deputyGeneral == "ofl__godsunquan" then
        player.deputyGeneral = "ofl_le__godsunquan"
        room:broadcastProperty(player, "deputyGeneral")
      end
      room:handleAddLoseSkills(player, "-ofl__sibian|-ofl__qihua|-ofl__due|ofl__shenjiang|ofl__shengshou|ofl__shifeng")
    else
      if player.general == "ofl__godsunquan" then
        player.general = "ofl_dle__godsunquan"
        room:broadcastProperty(player, "general")
      end
      if player.deputyGeneral == "ofl__godsunquan" then
        player.deputyGeneral = "ofl_dle__godsunquan"
        room:broadcastProperty(player, "deputyGeneral")
      end
      room:handleAddLoseSkills(player, "-ofl__sibian|-ofl__qihua|-ofl__due|ofl__mobian|ofl__yanshi|ofl__poyu")
    end
  end,
})

return sibian
