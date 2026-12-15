-- General: tj007__mouguojia (谋郭嘉)  Skill: 先谋
-- adapted from tenyear/pkg/tenyear_mou/skills/xianmou.lua (FreeKill community package, GPL-3.0)


local tj007__xianmou = fk.CreateSkill {
  name = "tj007__xianmou",
  tags = { Skill.Switch },
  related_skills = { "tj007__yiji" },
}

Fk:loadTranslationTable{
  ["tj007__xianmou"] = "先谋",
  [":tj007__xianmou"] = "转换技，游戏开始时可自选状态。每回合结束时，若你本回合不因使用装备牌而失去过牌，你可以：①观看牌堆顶的五张牌并获得其中至多X张，若未达到X张，你获得“遗计”直到你下次发动此项；②观看一名角色的手牌并弃置其中至多X张，若达到X张，你进行一次【闪电】判定（X为你本回合不因使用装备牌而失去的牌数+1）。",

  ["#tj007__xianmou_yang-invoke"] = "先谋：你可以观看牌堆顶五张牌，获得至多%arg张",
  ["#tj007__xianmou_yin-invoke"] = "先谋：你可以观看一名角色手牌，弃置其至多%arg张牌",
  ["#tj007__xianmou_yang-choose"] = "先谋：你可以获得至多%arg张牌，若未达到，则获得“遗计”",
  ["#tj007__xianmou_yin-choose"] = "先谋：你可以弃置其至多%arg张手牌，若达到%arg张，你进行【闪电】判定",

}

local U = require "packages.utility.utility"

--- 本回合「不因使用装备牌」而失去的牌数：使用装备牌时离开手牌的那张牌不算，其余失去（手牌区、装备区）都算
---@param player ServerPlayer
local function lostNum(player)
  local sum = 0
  player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.from == player and not (move.to == player and (move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip)) then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            not (move.moveReason == fk.ReasonUse and Fk:getCardById(info.cardId).type == Card.TypeEquip) then
            sum = sum + 1
          end
        end
      end
    end
  end, Player.HistoryTurn)
  return sum
end

tj007__xianmou:addEffect(fk.TurnEnd, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj007__xianmou.name) and lostNum(player) > 0 then
      if player:getSwitchSkillState(tj007__xianmou.name) == fk.SwitchYang then
        return true
      else
        return table.find(player.room.alive_players, function(p)
          return not p:isKongcheng()
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    -- X = 失去的牌数 + 1
    local sum = lostNum(player) + 1
    if player:getSwitchSkillState(tj007__xianmou.name) == fk.SwitchYang then
      if room:askToSkillInvoke(player, {
        skill_name = tj007__xianmou.name,
        prompt = "#tj007__xianmou_yang-invoke:::"..sum,
      }) then
        event:setCostData(self, { choice = sum })
        return true
      end
    else
      local targets = table.filter(room.alive_players, function(p)
        return not p:isKongcheng()
      end)
      local to = room:askToChoosePlayers(player, {
        skill_name = tj007__xianmou.name,
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj007__xianmou_yin-invoke:::"..sum,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to, choice = sum })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    U.SetSwitchSkillState(player, tj007__xianmou.name, player:getSwitchSkillState(tj007__xianmou.name, false))
    local sum = event:getCostData(self).choice
    if player:getSwitchSkillState(tj007__xianmou.name, true) == fk.SwitchYang then
      if player:getMark("tj007__xianmou_yiji") > 0 then
        room:setPlayerMark(player, "tj007__xianmou_yiji", 0)
        room:handleAddLoseSkills(player, "-tj007__yiji")
      end
      local ids = room:getNCards(5)
      local x = sum
      sum = math.min(sum, #ids)
      local cards = room:askToChooseCards(player, {
        target = player,
        min = 0,
        max = sum,
        flag = { card_data = {{ "Top", ids }} },
        skill_name = tj007__xianmou.name,
        prompt = "#tj007__xianmou_yang-choose:::" .. sum,
      })
      if #cards > 0 then
        room:obtainCard(player, cards, false, fk.ReasonJustMove, player, tj007__xianmou.name)
        if player.dead then return end
      end
      -- 「若未达到X张」：按真正的 X 比较（X 大于五时一定达不到）
      if #cards < x and not player:hasSkill("tj007__yiji", true) then
        room:setPlayerMark(player, "tj007__xianmou_yiji", 1)
        room:handleAddLoseSkills(player, "tj007__yiji")
      end
    else
      local to = event:getCostData(self).tos[1]
      local cards = {}
      if to == player then
        cards = room:askToDiscard(player, {
          min_num = 1,
          max_num = sum,
          include_equip = false,
          skill_name = tj007__xianmou.name,
          prompt = "#tj007__xianmou_yin-choose:::" .. sum,
          cancelable = true,
          skip = true,
        })
      else
        -- 牌面：观看其手牌并弃置「其中」至多X张（只能弃手牌）
        cards = room:askToChooseCards(player, {
          target = to,
          min = 0,
          max = sum,
          flag = { card_data = { { "$Hand", to:getCardIds("h") } } },
          skill_name = tj007__xianmou.name,
          prompt = "#tj007__xianmou_yin-choose:::"..sum,
        })
      end
      if #cards > 0 then
        room:throwCard(cards, tj007__xianmou.name, to, player)
        if player.dead then return end
      end
      -- 牌面：若弃置达到X张，你进行一次【闪电】判定（官方是「其没有手牌」）
      if #cards >= sum then
        local judge = {
          who = player,
          reason = "lightning",
          pattern = ".|2~9|spade",
        }
        room:judge(judge)
        if judge:matchPattern() and not player.dead then
          room:damage{
            to = player,
            damage = 3,
            damageType = fk.ThunderDamage,
            skillName = "lightning_skill",
          }
        end
      end
    end
  end,
})

tj007__xianmou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj007__xianmou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::tj007__xianmou:yang", "tymou_switch:::tj007__xianmou:yin" },
      skill_name = tj007__xianmou.name,
      prompt = "#tymou_switch-choice:::tj007__xianmou",
    })
    choice = choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin
    U.SetSwitchSkillState(player, tj007__xianmou.name, choice)
  end,
})

-- AI：阳——总发动，拿满上限（挑最值钱的）；阴——看手牌最多的敌人，弃其最值钱的牌。
--     阴的【闪电】判定：体力≤3 时少弃一张避开（上限只有 1 时照弃），体力高时弃满。游戏开始的状态用默认（阳）。
tj007__xianmou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

tj007__xianmou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

tj007__xianmou:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data or {}
    local ids = {}
    for _, area in ipairs(ai.data.data or {}) do table.insertTable(ids, area[2]) end
    local max = ex.max or 1
    local to = ex.to and ai.room:getPlayerById(ex.to)
    if to and to ~= ai.player and (ex.prompt or ""):startsWith("#tj007__xianmou_yin") then
      if not ai:isEnemy(to) then return {}, 0 end
      if max > 1 and #ids >= max and ai.player.hp <= 3 then max = max - 1 end
    end
    ai:sortCards(ids, "keep_value", true)
    return table.slice(ids, 1, math.min(max, #ids) + 1), 1
  end,
})

return tj007__xianmou
