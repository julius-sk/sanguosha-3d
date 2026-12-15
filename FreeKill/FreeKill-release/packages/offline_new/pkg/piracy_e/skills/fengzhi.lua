
local fengzhi = fk.CreateSkill {
  name = "ofl__fengzhi",
}

Fk:loadTranslationTable{
  ["ofl__fengzhi"] = "锋至",
  [":ofl__fengzhi"] = "你可以令攻击范围内的角色选择是否代替你使用或打出【杀】或【闪】，然后响应的角色与你各摸一张牌。",

  ["#ofl__fengzhi"] = "锋至：你可以令攻击范围内的角色选择是否代替你使用或打出【杀】或【闪】",
  ["#ofl__fengzhi-ask"] = "锋至：你可以替 %src 使用或打出【%arg】并与其各摸一张牌",
}

fengzhi:addEffect("viewas", {
  mute_card = true,
  pattern = "slash,jink",
  prompt = "#ofl__fengzhi",
  interaction = function(self, player)
    local all_names = { "slash", "jink" }
    local names = player:getViewAsCardNames(fengzhi.name, all_names)
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 or self.interaction.data == nil then return end
    local c = Fk:cloneCard(self.interaction.data)
    c.skillName = fengzhi.name
    return c
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:playCardEmotionAndSound(player, use.card)
    if #use.tos > 0 and not use.noIndicate then
      room:doIndicate(player, use.tos)
    end

    local targets = table.filter(room:getOtherPlayers(player), function(p)
      return player:inMyAttackRange(p)
    end)
    if #targets == 0 then return " " end
    for _, p in ipairs(targets) do
      local respond = room:askToResponse(p, {
        skill_name = fengzhi.name,
        pattern = use.card.trueName,
        prompt = "#ofl__fengzhi-ask:"..player.id.."::"..use.card.trueName,
        cancelable = true,
      })
      if respond then
        respond.skipDrop = true
        room:responseCard(respond)
        if not p.dead then
          p:drawCards(1, fengzhi.name)
        end
        if not player.dead then
          player:drawCards(1, fengzhi.name)
        end
        if not respond.nullified then
          use.card = respond.card
          return
        else
          room:moveCards({
            ids = room:getSubcardsByRule(respond.card, { Card.Processing }),
            toArea = Card.DiscardPile,
            moveReason = fk.ReasonResponse,
          })
        end
      end
    end
    return fengzhi.name
  end,
  enabled_at_play = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return player:inMyAttackRange(p)
    end)
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      table.find(Fk:currentRoom().alive_players, function(p)
        return player:inMyAttackRange(p)
      end)
  end,
})

return fengzhi
