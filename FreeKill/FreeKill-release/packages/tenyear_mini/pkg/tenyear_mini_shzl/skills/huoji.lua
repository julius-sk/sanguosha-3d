
local huoji = fk.CreateSkill {
  name = "ty_m__huoji",
}

Fk:loadTranslationTable{
  ["ty_m__huoji"] = "火计",
  [":ty_m__huoji"] = "你可以将一张红色牌当【火攻】使用。若有角色因你使用的【火攻】进入濒死状态，其在濒死结算中不能使用【桃】或【酒】。",

  ["#ty_m__huoji"] = "火计：你可以将一张红色牌当【火攻】使用",

  ["$ty_m__huoji1"] = "",
  ["$ty_m__huoji2"] = "",
}

huoji:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#huoji",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = huoji.name
    card:addSubcard(cards[1])
    return card
  end,
})

huoji:addEffect(fk.EnterDying, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(huoji.name) and
      data.damage and data.damage.card and data.damage.card.trueName == "fire_attack" and
      data.damage.from == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player.room:setPlayerMark(target, "ty_m__huoji-phase", 1)
  end,
})

huoji:addEffect(fk.AfterDying, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("ty_m__huoji-phase") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(target, "ty_m__huoji-phase", 0)
  end,
})

huoji:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player.dying and player:getMark("ty_m__huoji-phase") > 0 then
      return card.trueName == "peach" or card.trueName == "analeptic"
    end
  end,
})

return huoji
