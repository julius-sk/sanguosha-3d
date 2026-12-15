-- 谋黄盖 (tj190__mouhuanggai) / 烈计 (tj190__lieji)
-- adapted from tenyear/pkg/tenyear_mou/skills/lieji.lua (FreeKill community package, GPL-3.0); part 2 original

local tj190__lieji = fk.CreateSkill {
  name = "tj190__lieji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj190__lieji"] = "烈计",
  [":tj190__lieji"] = "锁定技，①当你使用一张锦囊牌后，你明置手牌中所有的伤害牌，你使用这些牌时造成的伤害+1；②当你对一名角色造成火焰伤害后，你获得一点护甲并摸一张牌，然后令其减1点体力上限。",

  ["@@tj190__lieji-inhand"] = "烈计",
}

local MARK = "@@tj190__lieji-inhand"

tj190__lieji:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card.type == Card.TypeTrick and player:hasSkill(tj190__lieji.name) and
      table.find(player:getCardIds("h"), function(id)
        local card = Fk:getCardById(id)
        return card.is_damage_card and card:getMark(MARK) == 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getCardIds("h")) do
      local card = Fk:getCardById(id)
      if card.is_damage_card and card:getMark(MARK) == 0 then
        room:setCardMark(card, MARK, 1)
        -- 明置：用公共机制（pkg/cards/skills/tj_shown.lua）的标记，可见性由全局规则处理
        room:setCardMark(card, "@@tj_shown-inhand", 1)
      end
    end
  end,
})

-- cards revealed by this skill deal +1 damage when you use them
tj190__lieji:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    if target ~= player then return false end
    if data.card:getMark(MARK) > 0 then return true end
    return table.find(Card:getIdList(data.card), function(id)
      return Fk:getCardById(id):getMark(MARK) > 0 and table.contains(player:getCardIds("h"), id)
    end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})


tj190__lieji:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj190__lieji.name) and data.damageType == fk.FireDamage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeShield(player, 1)
    if not player.dead then
      player:drawCards(1, tj190__lieji.name)
    end
    if not data.to.dead then
      room:changeMaxHp(data.to, -1)
    end
  end,
})

return tj190__lieji
