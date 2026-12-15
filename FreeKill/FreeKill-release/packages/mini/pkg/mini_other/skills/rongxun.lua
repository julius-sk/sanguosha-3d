
local rongxun = fk.CreateSkill{
  name = "mini__rongxun",
}

Fk:loadTranslationTable{
  ["mini__rongxun"] = "戎训",
  [":mini__rongxun"] = "当一种普通锦囊牌首次对你生效时，你摸一张牌；当一种普通锦囊牌第二次对你生效时，你记录此牌名。"..
  "出牌阶段限一次，你可以将一张手牌当作你记录过的牌名使用。",

  ["#mini__rongxun"] = "戎训：将一张手牌当作记录过的牌名使用",
  ["@$mini__rongxun"] = "戎训",

  ["$mini__rongxun1"] = "得到兔子的训练，我们一定会雄起。",
  ["$mini__rongxun2"] = "等我们回去，定会绽放应有的光辉。",
}

rongxun:addEffect("viewas", {
  anim_type = "control",
  prompt = "#mini__rongxun",
  interaction = function (self, player)
    return UI.CardNameBox { choices = player:getTableMark("@$mini__rongxun") }
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getHandlyIds(), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local c = Fk:cloneCard(self.interaction.data)
    c.skillName = rongxun.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_play = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
})

rongxun:addEffect(fk.CardEffecting, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(rongxun.name) and
      data.card:isCommonTrick() and
      (not table.contains(player:getTableMark(rongxun.name), data.card.name) or
      not table.contains(player:getTableMark("@$mini__rongxun"), data.card.name))
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:addTableMarkIfNeed(player, rongxun.name, data.card.name) then
      player:drawCards(1, rongxun.name)
    else
      room:addTableMark(player, "@$mini__rongxun", data.card.name)
    end
  end,
})

return rongxun
