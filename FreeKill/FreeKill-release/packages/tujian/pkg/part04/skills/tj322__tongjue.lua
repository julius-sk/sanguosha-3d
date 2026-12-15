-- General: tj322__jieliuyan (界刘焉)  Skill: 通绝
-- adapted from jsrg/pkg/beginning/skills/tongjue.lua (FreeKill community package, GPL-3.0)

local tj322__tongjue = fk.CreateSkill {
  name = "tj322__tongjue",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj322__tongjue"] = "通绝",
  [":tj322__tongjue"] = "主公技，出牌阶段限一次，你可以将任意张手牌交给等量的其他群势力角色各一张，若如此做后，你本回合对其造成伤害时，你可令其免疫此伤害然后摸一张牌。",

  ["#tj322__tongjue-prevent"] = "通绝：是否防止对 %dest 造成的伤害，然后摸一张牌？",
  ["#tj322__tongjue"] = "通绝：你可以将手牌分配给其他群势力角色各一张",
}

tj322__tongjue:addEffect("active", {
  anim_type = "support",
  prompt = "#tj322__tongjue",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj322__tongjue.name, Player.HistoryPhase) == 0 and not player:isKongcheng() and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p.kingdom == "qun"
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return p.kingdom == "qun"
    end)
    -- 逐张交给（不用 askToYiji：引擎 AI 在分配面板上会回复空目标导致报错）
    local mark = player:getTableMark("tj322__tongjue-turn")
    local first = true
    while not player.dead and not player:isKongcheng() do
      targets = table.filter(targets, function(p) return not p.dead and not table.contains(mark, p.id) end)
      if #targets == 0 then break end
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
        min_card_num = 1,
        max_card_num = 1,
        min_num = 1,
        max_num = 1,
        targets = targets,
        pattern = ".|.|.|hand",
        skill_name = tj322__tongjue.name,
        prompt = "#tj322__tongjue",
        cancelable = not first,
        will_throw = false,
      })
      if #tos ~= 1 or #cards ~= 1 then
        if first then
          tos, cards = { table.random(targets) }, { table.random(player:getCardIds("h")) }
        else
          break
        end
      end
      first = false
      table.insert(mark, tos[1].id)
      room:moveCardTo(cards, Card.PlayerHand, tos[1], fk.ReasonGive, tj322__tongjue.name, nil, false, player)
    end
    room:setPlayerMark(player, "tj322__tongjue-turn", mark)
  end,
})

-- 牌面：本回合你对其造成伤害时，可令其免疫此伤害，然后你摸一张牌（官方是本回合不能对其使用牌）
tj322__tongjue:addEffect(fk.DamageCaused, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      table.contains(player:getTableMark("tj322__tongjue-turn"), data.to.id)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tj322__tongjue.name,
      prompt = "#tj322__tongjue-prevent::" .. data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player:drawCards(1, tj322__tongjue.name)
  end,
})

-- AI：有其他群势力队友且手牌≥3 时发动，每名群势力队友给一张最不值钱的手牌，不给敌人。
-- 技能里的 askToChooseCardsAndPlayers 会先找到这里，转交给 ex__choose_skill 那一层。
tj322__tongjue:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if player:getHandcardNum() < 3 then return nil end
    if not table.find(ai.room:getOtherPlayers(player, false), function(p)
      return p.kingdom == "qun" and ai:isFriend(p)
    end) then return nil end
    return { {}, {} }, 30
  end,
})

local function tongjuePlan(ai)
  if ai.mem.tongjue ~= nil then return ai.mem.tongjue end
  local plan = false
  local to = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  if to and #cards > 0 and (ai.player:getHandcardNum() > 1 or not ai.data[3]) then
    plan = { to, cards[1] }
  end
  ai.mem.tongjue = plan
  return plan
end
tj322__tongjue:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = tongjuePlan(ai)
    if not plan then return nil, 0 end
    return { plan[2] }, 1
  end,
  choose_players = function(self, ai)
    local plan = tongjuePlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

-- 本回合要伤到收过牌的角色：是队友就防止并摸一张
tj322__tongjue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return tj322__tongjue
