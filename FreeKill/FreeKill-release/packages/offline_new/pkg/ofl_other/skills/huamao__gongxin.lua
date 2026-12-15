local gongxin = fk.CreateSkill {
  name = "huamao__gongxin",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__gongxin"] = "攻心",
  [":huamao__gongxin"] = "出牌阶段限一次，你可以观看一名其他角色的手牌并可以展示其中的一张<font color='red'>♥</font>牌，"..
  "然后选择一项：1.将此牌置于牌堆顶；2.弃置此牌。",

  [":huamao__gongxin_inner"] = "出牌阶段限一次，你可以观看一名其他角色的手牌并可以展示其中的一张{1}牌，"..
  "然后选择一项：1.将此牌置于牌堆顶；2.弃置此牌。",
}

gongxin:addEffect("active", {
  anim_type = "control",
  prompt = "#gongxin",
  target_num = 1,
  card_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(gongxin.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = target:getCardIds("h")
    local hearts = table.filter(cards, function (id)
      return Fk:getCardById(id):getSuitString(true) == (player:getTableMark("huamao_suit")[gongxin.name] or "log_heart")
    end)
    local ids, choice = room:askToChooseCardsAndChoice(player, {
      cards = hearts,
      choices = { "gongxin_put", "gongxin_discard" },
      skill_name = gongxin.name,
      prompt = "#gongxin-view::" .. target.id,
      cancel_choices = {"Cancel"},
      min_num = 1,
      max_num = 1,
      all_cards = cards,
    })
    if choice == "gongxin_discard" then
      room:throwCard(ids, gongxin.name, target, player)
    elseif choice == "gongxin_put" then
      room:moveCardTo(ids, Card.DrawPile, nil, fk.ReasonPut, gongxin.name, nil, true)
    end
  end,
})

return gongxin
