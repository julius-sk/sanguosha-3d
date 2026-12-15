-- General: 关樾 (tj176__guanyue) / Skill: 守执（奋恚修改后的非锁定技版本）
-- adapted from tenyear/pkg/tenyear_huicui/skills/shouzhiEX.lua (FreeKill community package, GPL-3.0)
local tj176__shouzhi = fk.CreateSkill {
  name = "tj176__shouzhiEX",
}

Fk:loadTranslationTable{
  ["tj176__shouzhiEX"] = "守执",
  [":tj176__shouzhiEX"] = "一名角色的回合结束时，若你的手牌数比回合开始时多，你可以弃置一张手牌；比回合开始时少，你可以摸两张牌。",

  ["#tj176__shouzhi-draw"] = "守执：你可以摸两张牌",
  ["#tj176__shouzhi-discard"] = "守执：你可以弃置一张牌",
}

tj176__shouzhi:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj176__shouzhi.name) and
      player:getHandcardNum() ~= tonumber(player:getMark("@tj176__shouzhi-turn"))
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = tonumber(player:getMark("@tj176__shouzhi-turn"))
    n = n - player:getHandcardNum()
    if n > 0 then
      if room:askToSkillInvoke(player, {
        skill_name = tj176__shouzhi.name,
        prompt = "#tj176__shouzhi-draw",
      }) then
        event:setCostData(self, nil)
        return true
      end
    else
      local cards = player.room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj176__shouzhi.name,
        cancelable = true,
        prompt = "#tj176__shouzhi-discard",
        skip = true,
      })
      if #cards > 0 then
        event:setCostData(self, {cards = cards})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke("tj176__shouzhi")
    if event:getCostData(self) ~= nil then
      room:notifySkillInvoked(player, "tj176__shouzhi", "negative")
      room:throwCard(event:getCostData(self).cards, "tj176__shouzhi", player, player)
    else
      room:notifySkillInvoked(player, "tj176__shouzhi", "drawcard")
      player:drawCards(2, "tj176__shouzhi")
    end
  end,
})

-- 摸两张：纯收益
tj176__shouzhi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 弃一张：只在受伤且有「兴门」（因守执弃牌可回复1点体力）时弃最不值钱的手牌
tj176__shouzhi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    if not (ai.player:isWounded() and ai.player:hasSkill("tj176__xingmen")) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj176__shouzhi
