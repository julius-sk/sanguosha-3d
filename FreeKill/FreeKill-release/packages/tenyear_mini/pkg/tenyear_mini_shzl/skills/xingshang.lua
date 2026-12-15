
local xingshang = fk.CreateSkill{
  name = "ty_m__xingshang",
}

Fk:loadTranslationTable{
  ["ty_m__xingshang"] = "行殇",
  [":ty_m__xingshang"] = "其他角色进入濒死状态时，你摸一张牌；当其他角色死亡时，你可以获得其所有牌并回复1点体力。",

  ["$ty_m__xingshang1"] = "",
  ["$ty_m__xingshang2"] = "",
}

xingshang:addEffect(fk.EnterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(xingshang.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, xingshang.name)
  end,
})

xingshang:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xingshang.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not target:isNude() then
      room:obtainCard(player, target:getCardIds("he"), false, fk.ReasonPrey, player, xingshang.name)
      if player.dead then return end
    end
    room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = xingshang.name
    }
  end,
})

xingshang:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc
})

return xingshang
