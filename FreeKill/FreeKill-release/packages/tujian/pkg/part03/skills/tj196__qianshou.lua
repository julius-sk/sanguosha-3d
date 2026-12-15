-- General: tj196__luxun (陆逊)  Skill: 谦守
-- adapted from offline_new/pkg/shzj/skills/qianshou.lua (FreeKill community package, GPL-3.0)

local tj196__qianshou = fk.CreateSkill {
  name = "tj196__qianshou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj196__qianshou"] = "谦守",
  [":tj196__qianshou"] = "转换技，其他角色的回合开始时，若其体力值大于你或未处于连环状态，①你可以展示并交给其一张红色牌，本回合你不能使用牌且你与其不能成为牌的目标；②你可以令其展示并交给你一张牌，若此牌不为黑色，你失去1点体力。",

  ["#tj196__qianshou-yang"] = "谦守：是否交给 %dest 一张红色牌，令你本回合不能使用牌、你与其不能成为牌的目标？",
  ["#tj196__qianshou-yin"] = "谦守：是否令 %dest 交给你一张牌？若不为黑色，你失去1点体力",
  ["#tj196__qianshou-give"] = "谦守：请交给 %src 一张牌，若不为黑色，其失去1点体力",
  ["@@tj196__qianshou-turn"] = "谦守",
}

tj196__qianshou:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj196__qianshou.name) and target ~= player and
      (target.hp > player.hp or not target.chained) and not target.dead then
      if player:getSwitchSkillState(tj196__qianshou.name, false) == fk.SwitchYang then
        return not player:isNude()
      else
        return not target:isNude()
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tj196__qianshou.name, false) == fk.SwitchYang then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tj196__qianshou.name,
        pattern = ".|.|heart,diamond",
        prompt = "#tj196__qianshou-yang::"..target.id,
        cancelable = true,
      })
      if #card > 0 then
        event:setCostData(self, {tos = {target}, cards = card})
        return true
      end
    else
      if room:askToSkillInvoke(player, {
        skill_name = tj196__qianshou.name,
        prompt = "#tj196__qianshou-yin::"..target.id,
      }) then
        event:setCostData(self, {tos = {target}})
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if player:getSwitchSkillState(tj196__qianshou.name, true) == fk.SwitchYang then
      local card = event:getCostData(self).cards[1]
      player:showCards(card)
      if player.dead or target.dead or not table.contains(player:getCardIds("he"), card) then return end
      room:setPlayerMark(player, "@@tj196__qianshou-turn", 1)
      room:setPlayerMark(target, "@@tj196__qianshou-turn", 1)
      room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonGive, tj196__qianshou.name, nil, true, player)
    else
      local card = room:askToCards(target, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tj196__qianshou.name,
        prompt = "#tj196__qianshou-give:"..player.id,
        cancelable = false,
      })
      local color = Fk:getCardById(card[1]).color
      target:showCards(card)
      if player.dead or target.dead or not table.contains(target:getCardIds("he"), card[1]) then return end
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, tj196__qianshou.name, nil, true, target)
      if not player.dead and color ~= Card.Black then
        room:loseHp(player, 1, tj196__qianshou.name)
      end
    end
  end,
})

tj196__qianshou:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    -- 牌面：本回合你不能使用牌（官方只禁手牌）
    return player:getMark("@@tj196__qianshou-turn") > 0 and player:usedSkillTimes(tj196__qianshou.name, Player.HistoryTurn) > 0
  end,
  is_prohibited = function(self, from, to, card)
    return to:getMark("@@tj196__qianshou-turn") > 0
  end,
})

-- ①给红牌：只给友方，且自己牌 >= 3（本回合自己不能用牌、双方不能成为目标）
-- ②要牌：只向敌人要，且体力 >= 3（拿到非黑牌要失去体力）；也顺便把转换技翻回①
-- 被要牌的一方：发动者是友方就给最便宜的黑牌，是敌方就给最便宜的非黑牌
tj196__qianshou:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    if prompt:startsWith("#tj196__qianshou-give") then
      local src = ai.room:getPlayerById(tonumber(prompt:split(":")[2] or ""))
      local wantBlack = src ~= nil and ai:isFriend(src)
      local pick = table.find(cards, function(id) return (Fk:getCardById(id).color == Card.Black) == wantBlack end)
      return { pick or cards[1] }, 1
    end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3] or ""))
    if not (to and ai:isFriend(to)) or #ai.player:getCardIds("he") < 3 then return {}, 0 end
    return { cards[1] }, 1
  end,
})
tj196__qianshou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    return to ~= nil and ai:isEnemy(to) and ai.player.hp >= 3
  end,
})

return tj196__qianshou
