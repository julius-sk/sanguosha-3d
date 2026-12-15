
local zhuangshi = fk.CreateSkill {
  name = "ofl__zhuangshi",
}

Fk:loadTranslationTable{
  ["ofl__zhuangshi"] = "壮誓",
  [":ofl__zhuangshi"] = "出牌阶段开始时，你可以将体力值调整为1，然后你此阶段内使用牌无次数限制且不可被响应。",

  ["#ofl__zhuangshi-invoke"] = "壮誓：将体力值调整为1，本阶段使用牌无次数限制且不可响应",
  ["@@ofl__zhuangshi-phase"] = "壮誓",

  ["$ofl__zhuangshi1"] = "有延镇守汉中，问尔万夫谁开？",
  ["$ofl__zhuangshi2"] = "纵与天下为敌，为主有何不敢？",
}

zhuangshi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuangshi.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhuangshi.name,
      prompt = "#ofl__zhuangshi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./audio/system/losehp")
    if player.hp ~= 1 then
      room:changeHp(player, 1 - player.hp, nil, zhuangshi.name)
    end
    if not player.dead then
      room:setPlayerMark(player, "@@ofl__zhuangshi-phase", 1)
    end
  end,
})

zhuangshi:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@ofl__zhuangshi-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data:setDisresponsive(table.simpleClone(player.room.players))
  end,
})

zhuangshi:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("@@ofl__zhuangshi-phase") > 0 and card
  end,
})

return zhuangshi
