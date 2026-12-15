-- General: 许贡 (tj248__xugong) / Skill: 业仇 (tj248__yechou)
-- original。任意角色的结束阶段开始时检查；“刺”数量 = 翻开 + 扣置的总数。
-- 目标从你的“刺”里选一张（扣置的“刺”对其背面朝上）；弃牌可以弃手牌或装备区的牌。
local yechou = fk.CreateSkill{
  name = "tj248__yechou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj248__yechou"] = "业仇",
  [":tj248__yechou"] = "限定技，每个结束阶段，当你的“刺”数量等于你的体力值时，你可以选择一名已受伤的角色，令其选择你的一个翻开或扣置的“刺”，然后其需弃置一张花色点数等于该“刺”的牌，否则其失去全部体力并废除所有装备栏。",

  ["#tj248__yechou-choose"] = "业仇：你可以选择一名已受伤的角色，令其选择你的一张“刺”并弃置花色点数相同的牌，否则失去全部体力并废除所有装备栏",
  ["#tj248__yechou-pick"] = "业仇：选择 %src 的一张“刺”",
  ["#tj248__yechou-discard"] = "业仇：弃置一张%arg的牌，否则失去全部体力并废除所有装备栏",
  ["#tj248__yechou_pick"] = "%from 选择了“刺” %card",
}

yechou:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Finish and player:hasSkill(yechou.name) and
      player:usedSkillTimes(yechou.name, Player.HistoryGame) == 0 and
      #player:getPile("tj248__ci") > 0 and #player:getPile("tj248__ci") == player.hp and
      table.find(player.room.alive_players, function(p) return p:isWounded() end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return p:isWounded() end),
      min_num = 1, max_num = 1,
      skill_name = yechou.name, prompt = "#tj248__yechou-choose", cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local ids = player:getPile("tj248__ci")
    if #ids == 0 or to.dead then return end
    local id = ids[1]
    if #ids > 1 then
      id = room:askToChooseCard(to, {
        target = player,
        flag = { card_data = { { "tj248__ci", ids } } },
        skill_name = yechou.name,
        prompt = "#tj248__yechou-pick:" .. player.id,
      })
    end
    room:sendLog{ type = "#tj248__yechou_pick", from = to.id, card = { id } }
    local c = Fk:getCardById(id)
    local num = c.number
    local pattern = ".|" .. num .. "|" .. c:getSuitString()
    local discarded = room:askToDiscard(to, {
      min_num = 1, max_num = 1, include_equip = true,
      skill_name = yechou.name, pattern = pattern, cancelable = true,
      prompt = "#tj248__yechou-discard:::" .. c:getSuitString(true) .. c:getNumberStr(),
    })
    if #discarded == 0 and not to.dead then
      room:loseHp(to, to.hp, yechou.name)
      if not to.dead then
        local slots = to:getAvailableEquipSlots()
        if #slots > 0 then room:abortPlayerArea(to, slots) end
      end
    end
  end,
})

-- AI：业仇选体力最多的受伤敌人；被业仇时有对应的牌就一定弃（否则失去所有体力）
yechou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #tos == 0 then return {}, 0 end
    table.sort(tos, function(a, b) return a.hp > b.hp end)
    return { tos[1] }, 1
  end,
})
yechou:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return yechou
