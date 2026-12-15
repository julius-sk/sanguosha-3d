-- General: tj322__jieliuyan (界刘焉)  Skill: 图射
-- adapted from tenyear/pkg/tenyear_xinghuo/skills/tushe.lua (FreeKill community package, GPL-3.0)

local tj322__tushe = fk.CreateSkill {
  name = "tj322__tushe",
}

Fk:loadTranslationTable{
  ["tj322__tushe"] = "图射",
  [":tj322__tushe"] = "当你使用非装备牌指定目标后，你可以展示所有手牌，若其中没有基本牌，你摸X张牌（X为此牌指定的目标数）。",

}

tj322__tushe:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj322__tushe.name) and
      data.card.type ~= Card.TypeEquip and data.firstTarget and
      #data.use.tos > 0
  end,
  on_use = function(self, event, target, player, data)
    -- 牌面：可以展示所有手牌，若其中没有基本牌才摸牌（官方不展示，有基本牌时不能发动）
    if not player:isKongcheng() then
      player:showCards(player:getCardIds("h"))
    end
    if player.dead then return end
    if not table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).type == Card.TypeBasic
    end) then
      player:drawCards(#data.use.tos, tj322__tushe.name)
    end
  end,
})

-- AI：手里没有基本牌才发动（否则白白亮手牌）
tj322__tushe:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return not table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).type == Card.TypeBasic
    end)
  end,
})

return tj322__tushe
