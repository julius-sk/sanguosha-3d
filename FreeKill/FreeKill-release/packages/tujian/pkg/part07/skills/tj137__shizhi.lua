-- General: 张嶷 (tj137__zhangyi) / Skill: 矢志 (tj137__shizhi)
-- 图鉴原创；明置（shown）使用公共机制：卡牌标记 @@tj_shown-inhand（见 pkg/cards/skills/tj_shown.lua）
local shizhi = fk.CreateSkill{
  name = "tj137__shizhi",
}

Fk:loadTranslationTable{
  ["tj137__shizhi"] = "矢志",
  [":tj137__shizhi"] = "每回合结束时，若你有偶数张明置牌，你可以翻面，摸三张牌并明置之。",

  ["#tj137__shizhi-invoke"] = "矢志：你可以翻面，摸三张牌并明置之",
  ["@@tj_shown-inhand"] = "明置",
}

local SHOWN = "@@tj_shown-inhand"

shizhi:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(shizhi.name) then return end
    local n = #table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(SHOWN) ~= 0
    end)
    return n % 2 == 0 -- 没有明置牌按 0 张（偶数）算
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = shizhi.name, prompt = "#tj137__shizhi-invoke" })
  end,
  on_use = function(self, event, target, player, data)
    player:turnOver()
    if not player.dead then
      player:drawCards(3, shizhi.name, nil, SHOWN)
    end
  end,
})

-- AI (batch3): turn over + draw 3 only when the simulated result is positive (i.e. mostly when face down).
shizhi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    return ai:getBenefitOfEvents(function(logic)
      logic:turnOver(ai.player)
      logic:drawCards(ai.player, 3, self.skill_name)
    end) > 0
  end,
})

return shizhi
