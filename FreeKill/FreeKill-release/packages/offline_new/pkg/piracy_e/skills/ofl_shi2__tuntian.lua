
local tuntian = fk.CreateSkill {
  name = "ofl_shi2__tuntian",
  derived_piles = "ofl_shi2_field",
}

Fk:loadTranslationTable {
  ["ofl_shi2__tuntian"] = "屯田",
  [":ofl_shi2__tuntian"] = "你失去非伤害牌后，将牌堆顶一张牌置于你的武将牌上，称为“田”；"..
  "其他角色的回合开始时，若“田”比其手牌数少，你摸一张牌。",

  ["ofl_shi2_field"] = "田",

  ["$ofl_shi2__tuntian1"] = "粮草为行军根本，不可不重。",
  ["$ofl_shi2__tuntian2"] = "广屯良田，使民无饥馑，军有所依。",
}

tuntian:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuntian.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              not info.beforeCard.is_damage_card then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:addToPile("ofl_shi2_field", room:getNCards(1), true, tuntian.name)
  end,
})

tuntian:addEffect(fk.TurnStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(tuntian.name) and
      #player:getPile("ofl_shi2_field") < target:getHandcardNum()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, tuntian.name)
  end,
})

return tuntian
