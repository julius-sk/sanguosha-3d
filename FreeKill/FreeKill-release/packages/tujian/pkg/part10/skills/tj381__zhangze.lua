-- General: 孟获 (tj381__menghuo) / Skill: 瘴泽 (tj381__zhangze)
-- original；领域（domain）用 pkg/domain_util.lua；【毒】用用间篇的 es__poison
-- 取舍：
--   * 「游戏外的【毒】」是现场印的牌（黑桃 4），进入弃牌堆后销毁（引擎的 MarkEnum.DestructIntoDiscard），不会洗回牌堆。
--   * ①是「可以」，逐个回合询问；②③是锁定效果。
--   * ④做成分发给其他角色的主动技 tj381__zhangze&：其展示至少两张基本手牌，你选一个数（0 到展示的张数），
--     随机获得其中这么多张。「【毒】牌转化的牌」= 以【毒】为实体牌的转化牌（如蛮王的【杀】【酒】【南蛮入侵】）。
local zhangze = fk.CreateSkill {
  name = "tj381__zhangze",
  tags = { Skill.Compulsory },
  attached_skill_name = "tj381__zhangze&",
}

Fk:loadTranslationTable{
  ["tj381__zhangze"] = "瘴泽",
  [":tj381__zhangze"] = "领域2。锁定技，①领域内其他角色的回合开始时，你可以令其获得一张游戏外的【毒】。②领域内其他角色的手牌上限 -X（X 为其手牌中【毒】的数量）。③当领域内的角色因【毒】失去体力后，你摸一张牌。④领域内的其他角色于其出牌阶段限一次，其选择至少两张基本牌，然后你可以从这些牌中随机获得至多等量张牌，然后其本回合手牌上限 +1且本轮【毒】牌转化的牌对其无效。",

  ["#tj381__zhangze-invoke"] = "瘴泽：你可以令 %dest 获得一张【毒】",
  ["@@tj381__zhangze_immune-round"] = "瘴泽 免毒",
}

local D = require "packages.tujian.pkg.domain_util"
local X = 2

-- ①
zhangze:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(zhangze.name) and not target.dead and D.inDomain(player, target, X)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhangze.name,
      prompt = "#tj381__zhangze-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:printCard("es__poison", Card.Spade, 4)
    room:setCardMark(card, MarkEnum.DestructIntoDiscard, 1) -- 游戏外的牌：进入弃牌堆后销毁
    room:obtainCard(target, card, true, fk.ReasonJustMove, target, zhangze.name)
  end,
})

-- ②（以及④给的本回合手牌上限 +1）
zhangze:addEffect("maxcards", {
  correct_func = function(self, player)
    local n = player:getMark("tj381__zhangze_max-turn")
    local poison = #table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).name == "es__poison"
    end)
    if poison > 0 then
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        if p ~= player and p:hasSkill(zhangze.name) and D.inDomain(p, player, X) then
          n = n - poison
        end
      end
    end
    return n
  end,
})

-- ③
zhangze:addEffect(fk.HpLost, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhangze.name) and data.skillName == "poison" and D.inDomain(player, target, X)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, zhangze.name)
  end,
})

-- ④的后半：本轮【毒】牌转化的牌对其无效
zhangze:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    if data.to and data.to:getMark("@@tj381__zhangze_immune-round") > 0 and data.card:isVirtual() then
      return table.find(data.card.subcards, function(id)
        return Fk:getCardById(id, true).name == "es__poison"
      end) ~= nil
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.nullified = true
  end,
})

-- AI：①只给敌人塞【毒】；④只拿敌人展示的牌，且全拿（拿走的【毒】正面离开其手牌会令其失去体力）。
zhangze:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    local id = tonumber(prompt:split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isEnemy(to)
  end,
})

zhangze:addAI(Fk.Ltk.AI.newNumberStrategy {
  choose_interaction = function(self, ai)
    local spec = ai.data[4] or {}
    return spec.max or 1, 1
  end,
})

return zhangze
