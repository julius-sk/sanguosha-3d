-- General: 孙瑜 (tj380__sunyu) / Skill: 劝守 (tj380__quanshou)
-- adapted from tenyear/pkg/tenyear_huicui/skills/chanchu.lua (GPL-3.0)
local tj380__quanshou = fk.CreateSkill{
  name = "tj380__quanshou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj380__quanshou"] = "劝守",
  [":tj380__quanshou"] = "锁定技，你的回合开始时，你令所有角色各弃置1张手牌并选择支持你或反对你，若所有选择反对的角色弃置的牌点数之和不小于所有选择支持的角色弃置的牌点数之和，你失去1点体力并获得本次因此弃置的点数最大的牌；否则你令至多3名其他角色失去1点体力并随机获得这些角色各1张手牌。",

  ["#tj380__quanshou-ask"] = "劝守：请弃置一张手牌，并选择支持或反对 %src",
  ["tj380__quanshou_support"] = "支持",
  ["tj380__quanshou_against"] = "反对",
  ["#tj380__quanshou_result"] = "%from 的劝守结果：%arg 支持，%arg2 反对",
  ["#tj380__quanshou-choose"] = "劝守：令至多三名其他角色失去1点体力，并随机获得这些角色各一张手牌",

}

tj380__quanshou:addAuxActiveSkill("#tj380__quanshou_active", {
  card_num = 1,
  target_num = 0,
  interaction = UI.OptionBox { options = { "tj380__quanshou_support", "tj380__quanshou_against" }, direct_send = true },
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 1 then
      return { "tj380__quanshou_support", "tj380__quanshou_against" }
    end
    return {}
  end,
})

tj380__quanshou:addEffect(fk.TurnStart, {
  anim_type = "control",
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getAlivePlayers() })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return not p:isKongcheng()
    end)

    local req = Request:new(targets, "AskForUseActiveSkill")
    req.focus_text = tj380__quanshou.name
    req.focus_players = targets
    local extraData = {
      "#tj380__quanshou_active",
      "#tj380__quanshou-ask:"..player.id,
      false,
      {},
    }
    for _, p in ipairs(targets) do
      if table.find(p:getCardIds("h"), function (id)
        return not p:prohibitDiscard(id)
      end) then
        extraData[3] = false
      else
        extraData[3] = true
      end
      req:setData(p, extraData)
    end
    req:ask()

    local dat = {}
    for _, p in ipairs(targets) do
      local result = req:getResult(p)
      if result ~= "" then
        dat[p] = {
          cards = result.card.subcards,
          choice = result.interaction_data,
        }
      else
        local cards = table.filter(p:getCardIds("h"), function (id)
          return not p:prohibitDiscard(id)
        end)
        if #cards > 0 then
          dat[p] = {
            cards = room:tableRandomPick(cards, 1),
            choice = "tj380__quanshou_support",
          }
        else
          dat[p] = nil
        end
      end
    end

    local moves, cards, support, against = {}, {}, 0, 0
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if dat[p] then
        table.insert(moves, {
          ids = dat[p].cards,
          from = p,
          toArea = Card.DiscardPile,
          moveReason = fk.ReasonDiscard,
          skillName = tj380__quanshou.name,
          moveVisible = true,
          proposer = p,
        })
        table.insert(cards, dat[p].cards[1])
        if dat[p].choice == "tj380__quanshou_support" then
          support = support + Fk:getCardById(dat[p].cards[1]).number
        else
          against = against + Fk:getCardById(dat[p].cards[1]).number
        end
      end
    end
    if #moves > 0 then
      room:moveCards(table.unpack(moves))
    end

    room:sendLog{
      type = "#tj380__quanshou_result",
      from = player.id,
      arg = support,
      arg2 = against,
      toast = true,
    }
    if player.dead then return end

    if against >= support then
      room:loseHp(player, 1, tj380__quanshou.name)
      if player.dead then return end
      local max = 0
      for _, id in ipairs(cards) do
        max = math.max(max, Fk:getCardById(id).number)
      end
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id) and Fk:getCardById(id).number == max
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tj380__quanshou.name, nil, true, player)
      end
    elseif #room:getOtherPlayers(player, false) > 0 then
      targets = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 3,
        targets = room:getOtherPlayers(player, false),
        skill_name = tj380__quanshou.name,
        prompt = "#tj380__quanshou-choose",
        cancelable = true,
      })
      if #targets == 0 then return end
      room:sortByAction(targets)
      for _, p in ipairs(targets) do
        if not p.dead then
          room:loseHp(p, 1, tj380__quanshou.name)
        end
      end
      for _, p in ipairs(targets) do
        if player.dead then return end
        if not p:isKongcheng() then
          cards = room:tableRandomPick(p:getCardIds("h"), 1)
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tj380__quanshou.name, nil, false, player)
        end
      end
    end
  end,
})

-- AI（所有角色弃一张手牌并表态）：孙毓的友方（含自己）选「支持」，敌人选「反对」；弃点数大而不值钱的牌（尽量不弃【桃】）。
tj380__quanshou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "#tj380__quanshou_active" then -- 选失去体力的角色等：交给对应的面板策略
      if ai.command == "AskForUseActiveSkill" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux and aux ~= self then return aux:think(ai) end
      end
      return nil
    end
    local owner = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2]) or 0)
    local choice = (owner and ai:isFriend(owner)) and "tj380__quanshou_support" or "tj380__quanshou_against"
    local best, best_score
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      local score = c.number * 10 - ai:getCardValue(id, "keep_value") - (c.trueName == "peach" and 200 or 0)
      if not best_score or score > best_score then best, best_score = id, score end
    end
    if not best then return nil end
    return { { best }, {}, choice }, 1
  end,
})
-- 赢了以后令至多 3 名其他角色失去体力：选体力最少的至多 3 名敌人。
tj380__quanshou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    table.sort(tos, function(a, b) return a.hp < b.hp end)
    tos = table.slice(tos, 1, 4)
    return tos, #tos > 0 and 1 or 0
  end,
})

return tj380__quanshou
