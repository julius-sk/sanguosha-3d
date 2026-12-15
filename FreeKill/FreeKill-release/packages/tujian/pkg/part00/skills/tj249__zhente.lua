-- General: 陆郁生 (tj249__luyusheng)
-- Skill: 贞特 (tj249__zhente)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhente.lua (GPL-3.0)
local tj249__zhente = fk.CreateSkill {
  name = "tj249__zhente",
}

Fk:loadTranslationTable{
  ["tj249__zhente"] = "贞特",
  [":tj249__zhente"] = "当你成为其他角色使用基本牌或普通锦囊牌的目标后，你可以令其选择一项：1.本回合不能再使用与之颜色相同的牌；2.此牌对你无效。",

  ["#tj249__zhente-invoke"] = "贞特：是否令 %dest 选择此牌对你无效或不能再使用同色牌？",
  ["zhente1"] = "%arg对%src无效",
  ["zhente2"] = "本回合不能再使用%arg牌",
  ["@tj249__zhente-turn"] = "贞特",
}

tj249__zhente:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj249__zhente.name) and
      (data.card:isCommonTrick() or data.card.type == Card.TypeBasic) and data.from ~= player and not data.from.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj249__zhente.name,
      prompt = "#tj249__zhente-invoke::"..data.from.id,
    }) then
      event:setCostData(self, {tos = {data.from}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(data.from, {
      choices = {
        "zhente1:"..player.id.."::"..data.card:toLogString(),
        "zhente2:::"..data.card:getColorString(),
      },
      skill_name = tj249__zhente.name,
    })
    if choice:startsWith("zhente1") then
      data:setNullified(player)
    else
      room:addTableMark(data.from, "@tj249__zhente-turn", data.card:getColorString())
    end
  end,
})

tj249__zhente:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local colors = player:getTableMark("@tj249__zhente-turn")
    if #colors > 0 then
      return not card:matchVSPattern(".|.|^(" .. table.concat(colors, ",") .. ")")
    end
  end,
})

-- AI：只对敌人使用的牌发动。被要求选择的使用者：不在自己回合，或手里该颜色的牌不到两张时选“不能再用同色牌”，
-- 否则选“此牌对其无效”。
tj249__zhente:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})
tj249__zhente:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local c1 = table.find(choices, function(c) return c:startsWith("zhente1") end)
    local c2 = table.find(choices, function(c) return c:startsWith("zhente2") end)
    if not (c1 and c2) then return { choices[1] }, 0 end
    local player = ai.player
    if ai.room.current ~= player then return { c2 }, 1 end
    local color = c2:split(":")[4]
    local n = #table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getColorString() == color
    end)
    return { n >= 2 and c1 or c2 }, 1
  end,
})

return tj249__zhente
