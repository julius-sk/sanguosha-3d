-- General: 谋张昌蒲 (tj054__mouzhangchangpu) / Skill: 训谏
-- 原创实现。判断（待用户确认）：
--   * 「延时拼点」：你与伤害来源各扣置两张手牌作为拼点牌，先不亮出，本回合结束时再比；
--   * 「德扑单挑」：各自两张拼点牌 + 牌堆底亮出的三张公共牌，取最好的五张按德州扑克（Texas hold'em）牌型比大小；
--   * 赌注：赢家永久手牌上限+1、输家永久手牌上限-1（「开始均为1」理解为每次押上 1 点），
--     并且输家交给赢家两个阴阳鱼（输家不足两个也照样让赢家获得两个）；平局什么都不发生；
--   * 比完后拼点牌和公共牌进入弃牌堆。
local Z = require "packages.tujian.pkg.part09.zcp_util"

local xunjian = fk.CreateSkill {
  name = "tj054__xunjian",
}

Fk:loadTranslationTable{
  ["tj054__xunjian"] = "训谏",
  [":tj054__xunjian"] = "每回合限一次，当你受到伤害后，你可以摸一张牌且下一次发动“严教”亮出的牌数+1。若你的手牌数为全场最少，则改为摸两张牌；若你的体力值为全场最少，则“严教”亮出的牌数改为+2。然后若你与伤害来源的手牌上限均不为0且手牌数均不小于2，你可与其进行两次延时拼点然后防止你本回合下次受到的伤害，此回合结束时你们将各自的永久手牌上限（开始均为1)以及两个阴阳鱼作为赌注，用各自的两张拼点牌与牌堆底亮出的牌（开始为3)进行德扑单挑。",

  ["#tj054__xunjian-poker"] = "训谏：是否与 %dest 进行两次延时拼点（回合结束时德扑单挑）？",
  ["#tj054__xunjian-card"] = "训谏：选择两张手牌扣置作为拼点牌",
  ["$tj054__xunjian_poker"] = "训谏拼点",
  ["@@tj054__xunjian_prevent-turn"] = "训谏防伤",
  ["@tj054__xunjian_maxcards"] = "永久手牌上限",
  ["#tj054__xunjian_hand"] = "%from 的德扑牌型为 %arg",
  ["#tj054__xunjian_win"] = "%from 赢得德扑单挑",
  ["#tj054__xunjian_tie"] = "德扑单挑平局",
}

local PILE = "$tj054__xunjian_poker"

local function lowest(room, player, getter)
  return table.every(room.alive_players, function(p) return getter(player) <= getter(p) end)
end

xunjian:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xunjian.name) and
      player:usedSkillTimes(xunjian.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local fewest = lowest(room, player, function(p) return p:getHandcardNum() end)
    local weakest = lowest(room, player, function(p) return p.hp end)
    player:drawCards(fewest and 2 or 1, xunjian.name)
    room:addPlayerMark(player, "@tj054__yanjiao", weakest and 2 or 1)
    if player.dead then return end
    local from = data.from
    if not from or from.dead or from == player then return end
    if player:getMaxCards() == 0 or from:getMaxCards() == 0 then return end
    if player:getHandcardNum() < 2 or from:getHandcardNum() < 2 then return end
    if #player:getPile(PILE) > 0 or #from:getPile(PILE) > 0 then return end
    if not room:askToSkillInvoke(player, { skill_name = xunjian.name, prompt = "#tj054__xunjian-poker::" .. from.id }) then
      return
    end
    for _, p in ipairs{ player, from } do
      local ids = room:askToCards(p, {
        min_num = 2,
        max_num = 2,
        include_equip = false,
        skill_name = xunjian.name,
        prompt = "#tj054__xunjian-card",
        cancelable = false,
      })
      if #ids == 2 then
        p:addToPile(PILE, ids, false, xunjian.name, p, {})
      end
    end
    room:setPlayerMark(player, "@@tj054__xunjian_prevent-turn", 1)
    room:setPlayerMark(player, "tj054__xunjian_rival", from.id)
  end,
})

-- 防止本回合下次受到的伤害
xunjian:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj054__xunjian_prevent-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj054__xunjian_prevent-turn", 0)
    data:preventDamage()
  end,
})

-- 回合结束：德扑单挑
xunjian:addEffect(fk.TurnEnd, {
  anim_type = "special",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:getMark("tj054__xunjian_rival") ~= 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local rival = room:getPlayerById(player:getMark("tj054__xunjian_rival"))
    room:setPlayerMark(player, "tj054__xunjian_rival", 0)
    local mine, theirs = player:getPile(PILE), rival and rival:getPile(PILE) or {}
    if #mine < 2 or #theirs < 2 or player.dead or rival.dead then
      local left = table.connect(mine, theirs)
      if #left > 0 then room:moveCardTo(left, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, xunjian.name) end
      return
    end
    mine, theirs = table.simpleClone(mine), table.simpleClone(theirs)
    -- 牌堆底亮出三张公共牌
    local board = room:getNCards(3, "bottom")
    room:turnOverCardsFromDrawPile(player, board, xunjian.name)
    player:showCards(mine)
    rival:showCards(theirs)
    local s1 = Z.bestHand(table.connect(mine, board))
    local s2 = Z.bestHand(table.connect(theirs, board))
    room:sendLog{ type = "#tj054__xunjian_hand", from = player.id, arg = Z.handNames[s1[1] + 1] }
    room:sendLog{ type = "#tj054__xunjian_hand", from = rival.id, arg = Z.handNames[s2[1] + 1] }
    local r = Z.cmp(s1, s2)
    local winner, loser
    if r > 0 then winner, loser = player, rival elseif r < 0 then winner, loser = rival, player end
    if winner then
      room:sendLog{ type = "#tj054__xunjian_win", from = winner.id }
      room:addPlayerMark(winner, "@tj054__xunjian_maxcards", 1)
      room:addPlayerMark(winner, MarkEnum.AddMaxCards, 1)
      room:removePlayerMark(loser, "@tj054__xunjian_maxcards", 1)
      room:addPlayerMark(loser, MarkEnum.MinusMaxCards, 1)
      local fish = math.min(2, loser:getMark("@tj02__yinyangfish"))
      if fish > 0 then room:removePlayerMark(loser, "@tj02__yinyangfish", fish) end
      room:addPlayerMark(winner, "@tj02__yinyangfish", 2)
      if not winner:hasSkill("tj02__yinyangfish&", true) then
        room:handleAddLoseSkills(winner, "tj02__yinyangfish&", nil, false, true)
      end
    else
      room:sendLog{ type = "#tj054__xunjian_tie" }
    end
    local all = table.connect(mine, theirs)
    room:moveCardTo(all, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, xunjian.name)
    room:cleanProcessingArea(board, xunjian.name)
  end,
})

-- AI：摸牌部分总是发动；德扑单挑只和敌人打（双方各押两张手牌，自己还白得一次防伤），手牌至少 3 张时才打
xunjian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt or not prompt:startsWith("#tj054__xunjian-poker") then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    return to ~= nil and ai:isEnemy(to) and ai.player:getHandcardNum() >= 3
  end,
})
-- 扣置的两张：有对子就押对子，否则押两张点数最大的不值钱牌
xunjian:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local cheap = table.slice(cards, 1, math.max(4, #cards // 2) + 1)
    for i = 1, #cheap do
      for j = i + 1, #cheap do
        if Fk:getCardById(cheap[i]).number == Fk:getCardById(cheap[j]).number then return { cheap[i], cheap[j] }, 1 end
      end
    end
    table.sort(cheap, function(a, b) return Fk:getCardById(a).number > Fk:getCardById(b).number end)
    return table.slice(cheap, 1, 3), 1
  end,
})

return xunjian
