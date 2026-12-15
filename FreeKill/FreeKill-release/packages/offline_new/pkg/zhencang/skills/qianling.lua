
local qianling = fk.CreateSkill {
  name = "qianling",
}

Fk:loadTranslationTable{
  ["qianling"] = "潜聆",
  [":qianling"] = "出牌阶段限两次，你可以令至多三名角色与你展示手牌，然后你可以与其中一名黑色手牌数与你相同的角色交换手牌。",

  ["#qianling"] = "潜聆：令至多三名角色与你展示手牌，然后可以与黑色手牌数相同的角色交换手牌",
  ["#qianling-choose"] = "潜聆：你可以与其中一名角色交换手牌",
}

qianling:addEffect("active", {
  anim_type = "control",
  prompt = "#qianling",
  max_phase_use_time = 2,
  card_num = 0,
  min_target_num = 1,
  max_target_num = 3,
  can_use = function(self, player)
    return player:usedSkillTimes(qianling.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    return #selected < 3 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_cost = function(self, player, data)
    return { tos = player.room:sortByAction(data.tos) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    for _, p in ipairs(table.connect({ player }, effect.tos)) do
      if not p:isKongcheng() then
        p:showCards(p:getCardIds("h"))
      end
    end
    if player.dead then return end
    local n = #table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id).color == Card.Black
    end)
    local targets = table.filter(effect.tos, function (p)
      return #table.filter(p:getCardIds("h"), function (id)
        return Fk:getCardById(id).color == Card.Black
      end) == n and not p.dead
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#qianling-choose",
      skill_name = qianling.name,
      cancelable = true,
    })
    if #to > 0 then
      to = to[1]
      room:swapCards(player, {
        { player, player:getCardIds("h") },
        { to, to:getCardIds("h") },
      }, qianling.name)
    end
  end,
})

return qianling
