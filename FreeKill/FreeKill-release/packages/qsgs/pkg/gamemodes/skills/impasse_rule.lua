local rule = fk.CreateSkill {
  name = "#impasse_rule&",
}

Fk:loadTranslationTable{
  ["@impasse_frantic"] = "暴走",
  ["#impasse_baozou_over"] = "%from 暴走标记已耗尽，进入 <b>[绝境之战]</b> 事件",
  ["#impasse_fight_event"] = "由于轮次过高，强制进入 <b>[绝境之战]</b> 事件",
}

---@param player ServerPlayer
local function attachRandomSkill(player)
  local room = player.room
  local generals = Fk:getGeneralsRandomly(5, nil, { player.general })
  local t = {}
  for _, g in ipairs(generals) do
    table.insertTable(t, Fk.same_generals[g.trueName] or { g.name })
  end
  table.shuffle(t)
  for _, gname in ipairs(t) do
    local g = Fk.generals[gname]
    if g then
      local skills = g:getSkillNameList(false)
      table.shuffle(skills)
      for _, s in ipairs(skills) do
        if not table.find(room.players, function(p) return p:hasSkill(s) end) then
          room:handleAddLoseSkills(player, s)
          return
        end
      end
    end
  end
end

--遵循神杀代码 把一堆事情放GameStart做（放新月杀应该是这个时机）
rule:addEffect(fk.GamePrepared, {
  priority = 0.001,
  can_refresh = function(self, event, target, player, data)
    return player.role == "lord"
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local lord = player

    -- 上狮子
    local silverLion = room:getCardsFromPileByRule("silver_lion", 1)[1]
    if silverLion then
      room:moveCardTo(silverLion, Card.PlayerEquip, lord, fk.ReasonJustMove, "game_rule")
    end

    -- 拿boss技能
    if math.random() <= 0.5 then
      room:handleAddLoseSkills(lord, "impasse_silue|impasse_kedi")
    else
      room:handleAddLoseSkills(lord, "impasse_jishi|impasse_daji")
    end

    -- 改体力上限和体力
    local general = Fk.generals[lord.general]
    room:setPlayerProperty(lord, "maxHp", general.maxHp <= 3 and 7 or 8)
    room:setPlayerProperty(lord, "hp", lord.maxHp)

    -- 所有人随机获得技能
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead then attachRandomSkill(p) end
    end
  end,
})

-- 绝境之战特色暴怒
rule:addEffect(fk.HpChanged, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.role == "lord" and player:getMark("impasse_frantic") == 0 and player.hp <= 3
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room

    -- 暴走
    room:addPlayerMark(player, "impasse_frantic")
    room:addPlayerMark(player, "@impasse_frantic", #room.alive_players - 1)

    -- 掉上限
    room:changeMaxHp(player, 3 - player.maxHp)

    -- 技能
    room:handleAddLoseSkills(player, "impasse_guzhan|impasse_jizhan|impasse_duduan")

    -- 以下均为模仿虎牢关对主公加强
    player:throwAllCards("j")
    if player.chained then
      player:setChainState(false)
    end
    if not player.faceup then
      player:turnOver()
    end

    -- 抢动
    local round = room.logic:getCurrentEvent():findParent(GameEvent.Round)
    if round then round:shutdown() end
  end,
})

local function impasse_event(player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player)) do
    if not p.dead then
      local judge = {
        pattern = "peach,analeptic",
        who = p,
        reason = "game_rule",
      }
      room:judge(judge)
      if not judge:matchPattern() and not p.dead then
        room:loseHp(p, p.hp, "game_rule")
      end
    end
  end
end

-- 回合开始时，失去暴走，并进行判定
rule:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.role == "lord" and player:getMark("@impasse_frantic") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@impasse_frantic", 1)

    if player:getMark("@impasse_frantic") == 0 then
      room:sendLog {
        type = "#impasse_baozou_over",
        from = player.id,
      }

      impasse_event(player)
    end
  end,
})

-- 结束阶段即死
rule:addEffect(fk.EventPhaseStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player.role == "lord" and player.phase == Player.Finish and
      player:getMark("@impasse_frantic") == 0 and player:getMark("impasse_frantic") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:killPlayer {
      who = player,
    }
  end,
})

-- 拖下去的惩罚：每轮开始时debuff
rule:addEffect(fk.RoundStart, {
  can_refresh = function (self, event, target, player, data)
    if player.role ~= "lord" then return end
    local room = player.room
    local round = room:getBanner("RoundCount")
    if round >= 2 and round < 5 then return player:getMark("impasse_frantic") == 0 end
    if round >= 5 then return true end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local round = room:getBanner("RoundCount")
    if round >= 2 and round < 5 then
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if not p.dead then room:loseHp(p, 1, "game_rule") end
      end
    elseif round >= 5 then
      room:sendLog {
        type = "#impasse_fight_event",
      }
      impasse_event(player)
    end
  end,
})

return rule
