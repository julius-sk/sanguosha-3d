
local shiwang = fk.CreateSkill {
  name = "ofl_evil__shiwang",
}

Fk:loadTranslationTable{
  ["ofl_evil__shiwang"] = "蚀亡",
  [":ofl_evil__shiwang"] = "当你的手牌数小于X时，你可以将手牌摸至X+1（X为你已损失的体力值）。",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shiwang.name) and
      player:getHandcardNum() < player:getLostHp() + 1
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:getLostHp() + 1 - player:getHandcardNum(), shiwang.name)
  end,
}

shiwang:addEffect(fk.HpChanged, spec)
shiwang:addEffect(fk.MaxHpChanged, spec)
shiwang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(shiwang.name) and
      player:getHandcardNum() < player:getLostHp() + 1 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = spec.on_use,
})

shiwang:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:drawCards(ai.player, ai.player:getLostHp() + 1 - ai.player:getHandcardNum())
    end) >= 0
  end,
})

return shiwang
