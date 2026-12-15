-- General: 界刘禅 (tj112__jieliuchan) / Skill: 享乐
-- adapted from shzl/pkg/mountain/skills/xiangle.lua (GPL-3.0)
-- 判断：每轮结束时「发动一次放权」不在自己回合内，没有出牌阶段可跳过，直接执行放权的后半段（交牌并令其获得额外回合）。
local L = require "packages.tujian.pkg.part04.liuchan_util"

local xiangle = fk.CreateSkill {
  name = "tj112__xiangle",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj112__xiangle"] = "享乐",
  [":tj112__xiangle"] = "锁定技，当你成为一名角色使用【杀】的目标后，除非该角色弃置一张基本牌，否则此【杀】对你无效。每轮结束时，若你本轮未使用任何牌，你可弃置X张牌并翻面来发动一次“放权”。（X为你本局游戏的座次一半向下取整）",

  ["#tj112__xiangle-discard"] = "享乐：你须弃置一张基本牌，否则此【杀】对 %src 无效",
  ["#tj112__xiangle-fangquan"] = "享乐：你可以弃置 %arg 张牌并翻面，发动一次“放权”",
}

xiangle:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiangle.name) and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.from.dead or #room:askToDiscard(data.from, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = xiangle.name,
      cancelable = true,
      pattern = ".|.|.|.|.|basic",
      prompt = "#tj112__xiangle-discard:" .. player.id,
    }) == 0 then
      data.nullified = true
    end
  end,
})

xiangle:addEffect(fk.RoundEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(xiangle.name) then return false end
    local x = player.seat // 2
    if #player:getCardIds("he") < x then return false end
    return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      return e.data.from == player
    end, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = player.seat // 2
    if x == 0 then
      return room:askToSkillInvoke(player, { skill_name = xiangle.name, prompt = "#tj112__xiangle-fangquan:::0" })
    end
    local cards = room:askToDiscard(player, {
      min_num = x,
      max_num = x,
      include_equip = true,
      skill_name = xiangle.name,
      cancelable = true,
      skip = true,
      prompt = "#tj112__xiangle-fangquan:::" .. x,
    })
    if #cards == x then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self) and event:getCostData(self).cards or {}
    if #cards > 0 then room:throwCard(cards, xiangle.name, player, player) end
    if player.dead then return end
    player:turnOver()
    if player.dead then return end
    L.doGive(player, xiangle.name)
  end,
})

-- AI 两处 askToDiscard：
-- 1) 【杀】的使用者：刘禅是敌人就弃一张最不值钱的基本牌（不弃【桃】）让【杀】生效；
-- 2) 刘禅本人轮末「弃X张并翻面发动放权」：只在背面朝上（翻面=翻回正面）且有队友时发动，弃最不值钱的牌。
local function hasFriend(ai)
  return table.find(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isFriend(p) end) ~= nil
end
xiangle:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if prompt:startsWith("#tj112__xiangle-fangquan") then
      if ai.player.faceup or not hasFriend(ai) or #cards < data.min_num then return {}, 0 end
      return table.slice(cards, 1, data.min_num + 1), 1
    end
    local parts = prompt:split(":")
    local liuchan = parts[2] and ai.room:getPlayerById(tonumber(parts[2]))
    if not (liuchan and ai:isEnemy(liuchan)) then return {}, 0 end
    cards = table.filter(cards, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

-- X 为 0 时直接问是否发动：同上，背面朝上且有队友才发动
xiangle:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return not ai.player.faceup and hasFriend(ai)
  end,
})

-- 交牌并给额外回合：与放权相同
xiangle:addAI(Fk.Ltk.AI.reuse("tj112__fangquan", Fk.Ltk.AI.ChooseCardsAndPlayersStrategy))

return xiangle
