-- 火上浇油：对所有角色使用。目标依次展示手牌中所有的伤害牌，这些牌造成的伤害 +1。
local skill = fk.CreateSkill {
  name = "add_fuel_skill",
}

Fk:loadTranslationTable{
  ["@@add_fuel-inhand"] = "浇油",
}

skill:addEffect("cardskill", {
  prompt = "#add_fuel_skill",
  can_use = Util.GlobalCanUse,
  on_use = Util.GlobalOnUse,
  mod_target_filter = Util.TrueFunc,
  on_effect = function(self, room, effect)
    local to = effect.to
    if to.dead then return end
    local ids = table.filter(to:getCardIds("h"), function(id)
      return Fk:getCardById(id).is_damage_card
    end)
    if #ids == 0 then return end
    to:showCards(ids)
    for _, id in ipairs(ids) do
      if table.contains(to:getCardIds("h"), id) then
        room:setCardMark(Fk:getCardById(id), "@@add_fuel-inhand", 1)
      end
    end
  end,
})

-- 被标记的牌（或以其为实体牌的转化牌）被使用时伤害 +1
skill:addEffect(fk.PreCardUse, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    if target ~= player then return false end
    return table.find(Card:getIdList(data.card), function(id)
      return Fk:getCardById(id):getMark("@@add_fuel-inhand") > 0
    end) ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + 1
  end,
})

return skill
