
local aodou = fk.CreateSkill{
  name = "ofl__aodou",
}

Fk:loadTranslationTable{
  ["ofl__aodou"] = "鏖斗",
  [":ofl__aodou"] = "当你获得牌时，你可以将一张牌当【决斗】使用。",

  ["#ofl__aodou-use"] = "鏖斗：你可以将一张牌当【决斗】使用",
}

aodou:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(aodou.name) and
      (not player:isNude() or #player:getHandlyIds() > 0) and
      player:usedSkillTimes(aodou.name, Player.HistoryTurn) < 20 then
      for _, move in ipairs(data) do
        if move.to == player and
          (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip) then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = "duel",
      skill_name = aodou.name,
      prompt = "#ofl__aodou-use",
      cancelable = true,
      card_filter = {
        n = 1,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, { extra_data = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:useCard(event:getCostData(self).extra_data)
  end,
})

return aodou
