-- General: 星曹仁 (tj012__xingcaoren)
-- Skill: 肃军 (tj012__sujun)
-- adapted from tenyear/pkg/tenyear_star/skills/sujun.lua (GPL-3.0)
local tj012__sujun = fk.CreateSkill {
  name = "tj012__sujun",
}

Fk:loadTranslationTable{
  ["tj012__sujun"] = "肃军",
  [":tj012__sujun"] = "当你使用牌时，若你手牌中基本牌与非基本牌的数量相等，你可以摸两张牌。",
}

tj012__sujun:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj012__sujun.name) and
      2 * #table.filter(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).type == Card.TypeBasic
      end) == player:getHandcardNum()
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(2, tj012__sujun.name)
  end,
})

tj012__sujun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj012__sujun
