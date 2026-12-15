local gongxin = fk.CreateSkill {
  name = "ofl__gongxin",
}

Fk:loadTranslationTable{
  ["ofl__gongxin"] = "攻心",
  [":ofl__gongxin"] = "出牌阶段限一次，你可以观看一名其他角色的手牌，并可以展示其中一张<font color='red'>♥</font>牌，"..
  "然后将此牌置于牌堆顶或弃置此牌。当你受到伤害时，你可以对伤害来源发动一次〖攻心〗。",

  ["#ofl__gongxin"] = "攻心：观看一名其他角色的手牌，将其中一张<font color='red'>♥</font>牌置于牌堆顶或弃置",
  ["#ofl__gongxin-invoke"] = "攻心：你可以对 %dest 发动一次“攻心”",

  ["$ofl__gongxin1"] = "一眼看透你的心思。",
  ["$ofl__gongxin2"] = "你心中的防线已失陷，还不速速退走！",
}

gongxin:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__gongxin",
  target_num = 1,
  card_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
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
      return Fk:getCardById(id).suit == Card.Heart
    end)
    local ids, choice = room:askToChooseCardsAndChoice(player, {
      cards = hearts,
      choices = { "gongxin_discard", "gongxin_put" },
      skill_name = gongxin.name,
      prompt = "#gongxin-view::" .. target.id,
      cancel_choices = { "Cancel" },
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

gongxin:addEffect(fk.DamageInflicted, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gongxin.name) and
      data.from and not data.from:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = gongxin.name,
      prompt = "#ofl__gongxin-invoke::" .. data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skill = Fk.skills[gongxin.name]
    skill:onUse(room, {
      from = player,
      tos = { data.from },
    })
  end,
})

return gongxin
