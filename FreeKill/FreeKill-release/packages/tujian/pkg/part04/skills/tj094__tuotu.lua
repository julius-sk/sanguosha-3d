-- General: 谋刘备 (tj094__mouliubei) / Skill: 脱兔
-- 原创实现。【金蝉脱壳】用 gamemode 包（应变篇）的 crafty_escape：成为其他角色使用牌的目标时，
-- 若手牌只有这一张，可以使用它令那张牌对你无效并摸两张牌；因弃置失去它时摸一张牌。
local tuotu = fk.CreateSkill {
  name = "tj094__tuotu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj094__tuotu"] = "脱兔",
  [":tj094__tuotu"] = "锁定技，你的最后一张手牌视为【金蝉脱壳】。",
}

tuotu:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return player:hasSkill(tuotu.name) and player:getHandcardNum() == 1 and
      table.contains(player:getCardIds("h"), card.id) and Fk.all_card_types["crafty_escape"] ~= nil
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("crafty_escape", card.suit, card.number)
  end,
})

-- 手牌数变化时刷新视为效果
tuotu:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    if not player:hasSkill(tuotu.name, true) then return false end
    for _, move in ipairs(data) do
      if move.from == player or move.to == player then return true end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    player:filterHandcards()
  end,
})

return tuotu
