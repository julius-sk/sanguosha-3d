
local jince = fk.CreateSkill {
  name = "ofl_evil__jince",
}

Fk:loadTranslationTable{
  ["ofl_evil__jince"] = "尽策",
  [":ofl_evil__jince"] = "出牌阶段结束时，你可以摸两张牌。",
}

jince:addEffect(fk.EventPhaseEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jince.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, jince.name)
  end,
})

local AI = Fk.Ltk.AI
jince:addAI(AI.reuse("xiaoji", AI.InvokeStrategy))

return jince
