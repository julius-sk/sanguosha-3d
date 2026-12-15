
local jiaojin = fk.CreateSkill {
  name = "ol_heg__jiaojin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ol_heg__jiaojin"] = "骄矜",
  [":ol_heg__jiaojin"] = "锁定技，当你受到伤害时，若杀死你的奖励牌数小于4，你令杀死你的奖励牌数+1，然后防止此伤害。",
}

local H = require "packages.hegemony.util"

jiaojin:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasShownSkill(jiaojin.name) and
      (H.getSameKingdomPlayersNum(player.room, player) + 1 + ((player.room:getBanner(jiaojin.name) or {})[player] or 0)) < 4
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local banner = room:getBanner(jiaojin.name) or {}
    banner[player] = (banner[player] or 0) + 1
    room:setBanner(jiaojin.name, banner)
    data:preventDamage()
  end,
})

jiaojin:addEffect(fk.BeforeDrawCard, {
  can_refresh = function (self, event, target, player, data)
    if data.skillName == "kill" and (player.room:getBanner(jiaojin.name) or {})[player] then
      local death = player.room.logic:getCurrentEvent():findParent(GameEvent.Death, true).data
      return death.who == player
    end
  end,
  on_refresh = function (self, event, target, player, data)
    data.num = data.num + (player.room:getBanner(jiaojin.name) or {})[player]
  end,
})

return jiaojin
