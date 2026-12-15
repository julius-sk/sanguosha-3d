local kuangshi = fk.CreateSkill {
  name = "mini__kuangshi",
}

Fk:loadTranslationTable{
  ["mini__kuangshi"] = "匡势",
  [":mini__kuangshi"] = "出牌阶段限一次，你可以选择一名角色："..
  "若其区域内牌数小于体力上限，其将手牌摸至体力上限（至多摸五张），然后你可以观看并使用一张其获得的牌；"..
  "若其区域内牌数大于体力上限，令其将区域内牌数弃至体力上限（至多弃五张），然后你可以使用一张其弃置的牌。",

  ["#mini__kuangshi"] = "匡势：选择一名角色，其将区域内牌数摸或弃至体力上限，然后你可以使用其获得或弃置的一张牌",
  ["#mini__kuangshi-discard"] = "匡势：请弃置区域内的%arg张牌",
  ["#mini__kuangshi-use"] = "匡势：你可以使用其中一张牌",
}

kuangshi:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__kuangshi",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(kuangshi.name, Player.HistoryPhase) == 0
  end,
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if #to_select:getCardIds("hej") < to_select.maxHp then
      if to_select:getHandcardNum() < to_select.maxHp then
        return "draw"..math.min(to_select.maxHp - to_select:getHandcardNum(), 5)
      end
    elseif #to_select:getCardIds("hej") > to_select.maxHp then
      return "discard"..math.min(#to_select:getCardIds("hej") - to_select.maxHp, 5)
    end
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = {}
    if #target:getCardIds("hej") < target.maxHp then
      if target:getHandcardNum() < target.maxHp then
        cards = target:drawCards(math.min(target.maxHp - target:getHandcardNum(), 5), kuangshi.name)
        cards = table.filter(cards, function (id)
          return table.contains(target:getCardIds("h"), id)
        end)
      end
    elseif #target:getCardIds("hej") > target.maxHp then
      local n = math.min(#target:getCardIds("hej") - target.maxHp, 5)
      cards = table.filter(target:getCardIds("hej"), function (id)
        return not target:prohibitDiscard(id)
      end)
      cards = room:askToCards(target, {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = kuangshi.name,
        pattern = tostring(Exppattern{ id = cards }),
        cancelable = false,
        prompt = "#mini__kuangshi-discard:::"..n,
        expand_pile = target:getCardIds("j"),
      })
      room:throwCard(cards, kuangshi.name, target, target)
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id)
      end)
    end
    if #cards > 0 and not player.dead then
      room:askToUseRealCard(player, {
        pattern = cards,
        skill_name = kuangshi.name,
        prompt = "#mini__kuangshi-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
          expand_pile = cards,
        }
      })
    end
  end,
})

return kuangshi
