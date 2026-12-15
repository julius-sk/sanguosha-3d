-- General: 谋孙鲁育 (tj230__mousunluyu)
-- Skill: 穆穆 (tj230__mumu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/mumu.lua (GPL-3.0)
local mumu = fk.CreateSkill {
  name = "tj230__mumu",
}

Fk:loadTranslationTable{
  ["tj230__mumu"] = "穆穆",
  [":tj230__mumu"] = "出牌阶段开始时，你可以选择一项：1.弃置一名其他角色装备区里的一张牌，然后你本回合使用【杀】无次数限制；2.获得一名其他角色区域内的一张牌，然后你本回合不能使用牌指定其为目标；3.交换本轮你发动过“魅步”的两名角色的手牌。",

  ["tj230__mumu1"] = "弃置一名其他角色装备区里的一张牌，本回合使用【杀】无次数限制",
  ["tj230__mumu2"] = "获得一名其他角色区域内的一张牌，本回合不能使用牌指定其为目标",
  ["tj230__mumu3"] = "交换本轮你发动过“魅步”的两名角色的手牌",
  ["#tj230__mumu1-choose"] = "穆穆：选择一名角色，弃置其装备区里的一张牌",
  ["#tj230__mumu2-choose"] = "穆穆：选择一名角色，获得其区域内的一张牌",
  ["#tj230__mumu3-choose"] = "穆穆：选择两名本轮你发动过“魅步”的角色，交换其手牌",
  ["@@tj230__mumu-turn"] = "穆穆",
}

local function getMumuTargets(player, choice)
  local room = player.room
  if choice == "tj230__mumu1" then
    return table.filter(room:getOtherPlayers(player, false), function(p)
      return #p:getCardIds("e") > 0
    end)
  elseif choice == "tj230__mumu2" then
    return table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isAllNude()
    end)
  else
    return table.filter(room.alive_players, function(p)
      return table.contains(player:getTableMark("tj230__meibu_targets-round"), p.id)
    end)
  end
end

mumu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mumu.name) and player.phase == Player.Play and
      (#getMumuTargets(player, "tj230__mumu2") > 0 or #getMumuTargets(player, "tj230__mumu3") > 1)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = {"tj230__mumu1", "tj230__mumu2", "tj230__mumu3", "Cancel"}
    local choices = {}
    if #getMumuTargets(player, "tj230__mumu1") > 0 then table.insert(choices, "tj230__mumu1") end
    if #getMumuTargets(player, "tj230__mumu2") > 0 then table.insert(choices, "tj230__mumu2") end
    if #getMumuTargets(player, "tj230__mumu3") > 1 then table.insert(choices, "tj230__mumu3") end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = mumu.name,
    })
    if choice ~= "Cancel" then
      local n = choice == "tj230__mumu3" and 2 or 1
      local to = room:askToChoosePlayers(player, {
        targets = getMumuTargets(player, choice),
        min_num = n,
        max_num = n,
        skill_name = mumu.name,
        prompt = "#"..choice.."-choose",
        cancelable = true,
      })
      if #to == n then
        event:setCostData(self, {tos = to, choice = choice})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos
    local to = tos[1]
    local choice = event:getCostData(self).choice
    if choice == "tj230__mumu1" then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "e",
        skill_name = mumu.name,
      })
      room:throwCard(id, mumu.name, to, player)
      if not player.dead then
        room:setPlayerMark(player, "tj230__mumu_slash-turn", 1)
      end
    elseif choice == "tj230__mumu2" then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "hej",
        skill_name = mumu.name,
      })
      room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, mumu.name, nil, false, player)
      if not player.dead then
        room:addTableMarkIfNeed(player, "tj230__mumu_prohibit-turn", to.id)
        room:setPlayerMark(to, "@@tj230__mumu-turn", 1)
      end
    else
      if tos[1].dead or tos[2].dead then return end
      room:swapAllCards(player, tos, mumu.name)
    end
  end,
})

mumu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and card.trueName == "slash" and player:getMark("tj230__mumu_slash-turn") > 0
  end,
})

mumu:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and card and table.contains(from:getTableMark("tj230__mumu_prohibit-turn"), to.id)
  end,
})

-- AI：有带装备的敌人就选1（拆其装备，本回合【杀】不限次）；否则选2拿牌最多的敌人一张牌。
-- 选项3（交换两名“魅步”角色手牌）不用。选人询问按提示区分选项。
mumu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, c in ipairs({ "tj230__mumu1", "tj230__mumu2" }) do
      if table.contains(choices, c) and table.find(getMumuTargets(ai.player, c), function(p) return ai:isEnemy(p) end) then
        return { c }, 1
      end
    end
    return { "Cancel" }, 0
  end,
})
mumu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if ai.data[4].num ~= 1 then return {}, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return mumu
