-- General: 曹髦 (tj062__caomao)
-- Skill: 清正 (tj062__qingzheng)
-- adapted from mobile/pkg/mobile_lxxh/skills/qingzheng.lua (GPL-3.0)
local qingzheng = fk.CreateSkill {
  name = "tj062__qingzheng",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable{
  ["tj062__qingzheng"] = "清正",
  [":tj062__qingzheng"] = "持恒技，出牌阶段开始时，你可以弃置手牌中一种花色的所有牌，然后观看一名有手牌的其他角色的手牌，弃置其中一种花色的所有牌，若其被弃置的牌数小于你弃置的牌数，你对其造成1点伤害。",

  ["#tj062__qingzheng-card"] = "清正：你可以弃置手牌中一种花色的所有牌，然后观看一名角色的手牌并弃置其中一种花色",
  ["#tj062__qingzheng-choose"] = "清正：选择一名其他角色，观看其手牌并弃置其中一种花色",
  ["#tj062__qingzheng-throw"] = "清正：选择 %dest 的一张手牌，弃置其所有该花色的手牌（若弃置张数小于%arg，对其造成1点伤害）",
}

local suits = { "log_spade", "log_heart", "log_club", "log_diamond" }

qingzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingzheng.name) and player.phase == Player.Play and
      table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).suit ~= Card.NoSuit and not player:prohibitDiscard(id)
      end) ~= nil and table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local choices = table.filter(suits, function (s)
      return table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id):getSuitString(true) == s and not player:prohibitDiscard(id)
      end) ~= nil
    end)
    if #choices == 0 or #targets == 0 then return false end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "log_spade", "log_heart", "log_club", "log_diamond", "Cancel" },
      skill_name = qingzheng.name,
      prompt = "#tj062__qingzheng-card",
    })
    if not table.contains(suits, choice) then return false end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = qingzheng.name,
      prompt = "#tj062__qingzheng-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to, choice = choice})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local to = event:getCostData(self).tos[1]
    local my_throw = table.filter(player:getCardIds("h"), function (id)
      return not player:prohibitDiscard(id) and Fk:getCardById(id):getSuitString(true) == choice
    end)
    room:throwCard(my_throw, qingzheng.name, player, player)
    if player.dead or to.dead then return end
    local to_throw = {}
    if not to:isKongcheng() then
      -- look at the whole hand and point at one card: every card of that suit is discarded
      local id = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { to.general, to:getCardIds("h") } } },
        skill_name = qingzheng.name,
        prompt = "#tj062__qingzheng-throw::" .. to.id .. ":" .. #my_throw,
      })
      if not id or not table.contains(to:getCardIds("h"), id) then
        id = to:getCardIds("h")[1]
      end
      local suit = Fk:getCardById(id).suit
      to_throw = table.filter(to:getCardIds("h"), function(cid)
        return Fk:getCardById(cid).suit == suit
      end)
      room:throwCard(to_throw, qingzheng.name, to, player)
    end
    if #my_throw > #to_throw and not to.dead then
      room:doIndicate(player, {to})
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = qingzheng.name,
      }
    end
  end,
})

-- AI：有有手牌的敌人才发动；弃张数最接近2的一种花色（太多亏牌，太少难造成伤害）；选手牌最多的敌人
qingzheng:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    if not table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end) then return { "Cancel" }, 0 end
    local best, best_d
    for _, c in ipairs(ai.data[1]) do
      if c ~= "Cancel" then
        local n = #table.filter(player:getCardIds("h"), function(id)
          return Fk:getCardById(id):getSuitString(true) == c
        end)
        local d = math.abs(n - 2) + (n > 2 and 1 or 0)
        if n > 0 and (not best_d or d < best_d) then best, best_d = c, d end
      end
    end
    if best and best_d <= 2 then return { best }, 1 end
    return { "Cancel" }, 0
  end,
})
qingzheng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return qingzheng
