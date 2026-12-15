-- General: 赵昂 (tj068__zhaoang)
-- Skill: 忠节 (tj068__zhongjie)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhongjie.lua (GPL-3.0)
local tj068__zhongjie = fk.CreateSkill {
  name = "tj068__zhongjie",
}

Fk:loadTranslationTable{
  ["tj068__zhongjie"] = "忠节",
  [":tj068__zhongjie"] = "每轮各限一次：1.一名角色失去体力时，你可以令其回复1点体力并摸一张牌。2.一名角色进入濒死时，你可以令其重铸任意张牌。",

  ["#tj068__zhongjie-invoke"] = "忠节：你可以令 %dest 回复1点体力并摸一张牌",
  ["#tj068__zhongjie-recast"] = "忠节：你可以令 %dest 重铸任意张牌",
  ["#tj068__zhongjie-ask"] = "忠节：你可以重铸任意张牌",
}

-- 1. a character loses hp
tj068__zhongjie:addEffect(fk.HpLost, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj068__zhongjie.name) and not target.dead and
      player:getMark("tj068__zhongjie_recover-round") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj068__zhongjie.name,
      prompt = "#tj068__zhongjie-invoke::" .. target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj068__zhongjie_recover-round", 1)
    if target:isWounded() then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = tj068__zhongjie.name,
      }
    end
    if not target.dead then
      target:drawCards(1, tj068__zhongjie.name)
    end
  end,
})

-- 2. a character enters dying
tj068__zhongjie:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj068__zhongjie.name) and not target.dead and not target:isNude() and
      player:getMark("tj068__zhongjie_recast-round") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj068__zhongjie.name,
      prompt = "#tj068__zhongjie-recast::" .. target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj068__zhongjie_recast-round", 1)
    local cards = room:askToCards(target, {
      min_num = 1,
      max_num = 999,
      include_equip = true,
      skill_name = tj068__zhongjie.name,
      prompt = "#tj068__zhongjie-ask",
      cancelable = true,
    })
    if #cards > 0 then
      room:recastCard(cards, target, tj068__zhongjie.name)
    end
  end,
})

-- AI：两项都只对队友（含自己）发动；濒死重铸时留下【桃】【酒】，其余手牌全部重铸找救命牌（装备不动）。
tj068__zhongjie:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})
tj068__zhongjie:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local ids = table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return name ~= "peach" and name ~= "analeptic" and not table.contains(ai.player:getCardIds("e"), id)
    end)
    return ids, 1
  end,
})

return tj068__zhongjie
