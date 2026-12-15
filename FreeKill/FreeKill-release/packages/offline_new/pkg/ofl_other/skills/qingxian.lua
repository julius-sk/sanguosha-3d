local qingxian = fk.CreateSkill{
  name = "ofl__qingxian",
}

Fk:loadTranslationTable{
  ["ofl__qingxian"] = "清弦",
  [":ofl__qingxian"] = "出牌阶段限一次，你可以弃置至多X张牌并选择等量名其他角色（X为你已损失体力值），比较这些角色装备区内牌数和手牌数："..
  "装备区牌数较多，其失去1点体力；手牌数较多，其回复1点体力；相等，其摸一张牌。",

  ["#ofl__qingxian"] = "清弦：弃置至多%arg张牌并选择等量其他角色，根据其装备和手牌数关系执行效果",

  ["$ofl__qingxian1"] = "一曲广陵散，寄我悠悠心。",
  ["$ofl__qingxian2"] = "抚琴成调，怡然为趣。",
}

qingxian:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player)
    return "#ofl__qingxian:::"..player:getLostHp()
  end,
  min_card_num = 1,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(qingxian.name, Player.HistoryPhase) == 0 and player:isWounded()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player:getLostHp() and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player and #selected < #selected_cards
  end,
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return nil end
    if #to_select:getCardIds("e") < to_select:getHandcardNum() then
      return { {content = "heal_hp", type = "normal"} }
    elseif #to_select:getCardIds("e") == to_select:getHandcardNum() then
      return { {content = "draw1", type = "normal"} }
    elseif #to_select:getCardIds("e") > to_select:getHandcardNum() then
      return { {content = "lose_hp", type = "warning"} }
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    return #selected > 0 and #selected == #selected_cards
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:sortByAction(effect.tos)
    local mapper = {}
    for _, p in ipairs(effect.tos) do
      mapper[p] = #p:getCardIds("e") - p:getHandcardNum()
    end
    room:throwCard(effect.cards, qingxian.name, player, player)
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        if mapper[p] > 0 then
          room:loseHp(p, 1, qingxian.name, player)
        elseif mapper[p] == 0 then
          p:drawCards(1, qingxian.name)
        else
          room:recover {
            num = 1,
            skillName = qingxian.name,
            who = p,
            recoverBy = player,
          }
        end
      end
    end
  end,
})

return qingxian
