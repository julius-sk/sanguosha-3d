
local huoji = fk.CreateSkill {
  name = "wzzz__huoji",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__huoji_1v2"
    else
      return "wzzz__huoji_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__huoji"] = "火计",
  [":wzzz__huoji"] = "你可以将一张红色手牌当【火攻】使用。"..
  "你使用的【火攻】对目标角色生效时，你可以观看牌堆顶的四张牌，并可以选择其中一张代替该【火攻】需弃置的牌，然后将其余的牌置于牌堆顶。"..
  "每回合你每次因【火攻】对目标角色造成伤害后，本回合此技能观看牌堆顶的牌数-1。<br>"..
  "若为团队模式，修改为：你可以将一张红色手牌当【火攻】使用。"..
  "你的【火攻】改为你展示目标角色一张手牌，然后你可以弃置一张与此牌颜色相同的手牌对其造成1点火焰伤害。",

  [":wzzz__huoji_role"] = "你可以将一张红色手牌当【火攻】使用。"..
  "你使用的【火攻】对目标角色生效时，你可以观看牌堆顶的四张牌，并可以选择其中一张代替该【火攻】需弃置的牌，然后将其余的牌置于牌堆顶。"..
  "每回合你每次因【火攻】对目标角色造成伤害后，本回合此技能观看牌堆顶的牌数-1。",
  [":wzzz__huoji_1v2"] = "你可以将一张红色手牌当【火攻】使用。"..
  "你的【火攻】改为你展示目标角色一张手牌，然后你可以弃置一张与此牌颜色相同的手牌对其造成1点火焰伤害。",

  ["#wzzz__huoji"] = "火计：你可以将一张红色手牌当【火攻】使用",
  ["#wzzz__huoji-show"] = "对 %dest 使用火攻，展示其一张手牌",

  ["$wzzz__huoji1"] = "",
  ["$wzzz__huoji2"] = "",
}

huoji:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#wzzz__huoji",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = huoji.name
    card:addSubcard(cards[1])
    return card
  end,
})

huoji:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(huoji.name) and data.from == player and data.card.trueName == "fire_attack"
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeCardSkill("wzzz__huoji_skill")
  end,
})

return huoji
