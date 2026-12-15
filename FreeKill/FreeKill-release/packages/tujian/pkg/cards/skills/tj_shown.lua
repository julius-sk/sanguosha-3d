-- 「明置」手牌机制（用户的专属机制，见规则术语文档）：
-- 明置的手牌对所有角色可见，直到它离开手牌区或被「暗置」。
-- 用法：给手牌打上卡牌标记 "@@tj_shown-inhand" 即为明置，清掉即为暗置；
-- 该标记在牌离开手牌区时由引擎自动清除。下面的全局可见性规则让带标记的手牌对所有人可见，
-- 因此从其手牌里选牌（拆、顺等）时也能直接看到并指定这些牌。
local skill = fk.CreateSkill {
  name = "tj_shown_rule",
}

Fk:loadTranslationTable{
  ["tj_shown_rule"] = "明置",
  ["@@tj_shown-inhand"] = "明置",
}

skill:addEffect("visibility", {
  global = true,
  card_visible = function(self, player, card, toChoose)
    if card:getMark("@@tj_shown-inhand") ~= 0 and
      Fk:currentRoom():getCardArea(card.id) == Card.PlayerHand then
      return true
    end
  end,
})

return skill
