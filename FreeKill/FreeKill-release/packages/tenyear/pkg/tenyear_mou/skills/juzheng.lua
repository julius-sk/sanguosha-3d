
local juzheng = fk.CreateSkill{
  name = "juzheng",
}

Fk:loadTranslationTable{
  ["juzheng"] = "举政",
  [":juzheng"] = "出牌阶段限两次，你可以选择一名其他角色，与其比较手牌中伤害牌的数量："..
  "若你较多，你观看其手牌并选择弃置其中一张基本牌或普通锦囊牌，视为对其使用；若其较多，其随机弃置两张手牌。",

  ["#juzheng"] = "举政：选择一名角色，与其比较手牌中伤害牌的数量",
  ["#juzheng-discard"] = "举政：弃置其中一张牌，视为对其使用",

  ["$juzheng1"] = "",
  ["$juzheng2"] = "",
}

juzheng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#juzheng",
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedSkillTimes(juzheng.name, Player.HistoryPhase) or -1
  end,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(juzheng.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards1 = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id).is_damage_card
    end)
    local cards2 = table.filter(target:getCardIds("h"), function (id)
      return Fk:getCardById(id).is_damage_card
    end)
    local ids = table.filter(target:getCardIds("h"), function (id)
      return Fk:getCardById(id).type == Card.TypeBasic or Fk:getCardById(id):isCommonTrick()
    end)
    if #cards1 > #cards2 then
      if #ids == 0 then
        if not target:isKongcheng() then
          room:viewCards(player, {
            cards = target:getCardIds("h"),
            skill_name = juzheng.name,
            prompt = "$ViewCardsFrom:" .. target.id,
          })
        end
        return
      else
        local cards = room:askToChooseCards(player, {
          min = 1,
          max = 1,
          target = target,
          flag = { card_data = {{ target:toLogString(), target:getCardIds("h") }} },
          skill_name = juzheng.name,
          pattern = tostring(Exppattern{ id = ids }),
          prompt = "#juzheng-discard",
        })
        local card = Fk:getCardById(cards[1])
        room:throwCard(cards, juzheng.name, target, player)
        if not target.dead then
          room:useVirtualCard(card.name, nil, player, target, juzheng.name, true)
        end
      end
    elseif #cards1 < #cards2 then
      local cards = table.filter(target:getCardIds("h"), function (id)
        return not target:prohibitDiscard(id)
      end)
      room:throwCard(room:tableRandomPick(cards, 2), juzheng.name, target, target)
    end
  end,
})

return juzheng
