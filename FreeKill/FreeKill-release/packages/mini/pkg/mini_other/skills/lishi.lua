
local lishi = fk.CreateSkill {
  name = "mini__lishi",
}

Fk:loadTranslationTable{
  ["mini__lishi"] = "历史",
  [":mini__lishi"] = "每回合限一次，其他角色使用的与“舆图”同颜色的牌结算后，若此牌为基本牌或普通锦囊牌，你可以视为对其使用一张同名牌。",

  ["#mini__lishi-use"] = "历史：你可以视为对 %dest 对使用【%arg】",
}

lishi:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(lishi.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and not target.dead and
      player:getMark("@mini__dili-turn") ~= 0 and data.card:getColorString() == player:getMark("@mini__dili-turn") and
      player:canUseTo(Fk:cloneCard(data.card.name, nil, nil, lishi.name), target, { bypass_distances = true, bypass_times = true }) and
      player:usedSkillTimes(lishi.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = data.card.name,
      skill_name = lishi.name,
      prompt = "#mini__lishi-use::" .. target.id .. ":" .. data.card.name,
      cancelable = true,
      extra_data = {
        exclusive_targets = { target.id },
        bypass_distances = true,
        bypass_times = true,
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

return lishi
