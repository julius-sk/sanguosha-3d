-- General: 威曹彰 (tj027__weicaozhang) / Skill: 搏虎
-- original
local bohu = fk.CreateSkill {
  name = "tj027__bohu",
}

Fk:loadTranslationTable{
  ["tj027__bohu"] = "搏虎",
  [":tj027__bohu"] = "出牌阶段开始时你可以与一名其他角色拼点。若你赢，本回合你可以将同名字、同点数或同花色的两张牌当不可响应的【决斗】使用。若你没赢，你获得这些拼点牌。每名角色限一次，你令其进入濒死后你获得一点护甲并增加一点体力上限。",

  ["#tj027__bohu-choose"] = "搏虎：你可以与一名其他角色拼点，若赢，本回合可将两张同名/同点数/同花色的牌当不可响应的【决斗】使用",
  ["#tj027__bohu"] = "搏虎：将两张同名、同点数或同花色的牌当不可响应的【决斗】使用",
  ["@@tj027__bohu-turn"] = "搏虎",
}

bohu:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "duel",
  prompt = "#tj027__bohu",
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      local a, b = Fk:getCardById(selected[1]), Fk:getCardById(to_select)
      return a.trueName == b.trueName or a.number == b.number or
        (a.suit == b.suit and a.suit ~= Card.NoSuit)
    end
    return false
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local c = Fk:cloneCard("duel")
    c.skillName = bohu.name
    c:addSubcards(cards)
    return c
  end,
  before_use = function(self, player, use)
    use.disresponsiveList = table.simpleClone(player.room.players)
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@@tj027__bohu-turn") > 0
  end,
  enabled_at_response = Util.FalseFunc,
})

bohu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bohu.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return player:canPindian(p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj027__bohu-choose",
      skill_name = bohu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local pindian = player:pindian({to}, bohu.name)
    if player.dead then return end
    local result = pindian.results[to]
    if result and result.winner == player then
      room:setPlayerMark(player, "@@tj027__bohu-turn", 1)
    else
      local ids = {}
      if pindian.fromCard then
        table.insertTableIfNeed(ids, Card:getIdList(pindian.fromCard))
      end
      if result and result.toCard then
        table.insertTableIfNeed(ids, Card:getIdList(result.toCard))
      end
      ids = table.filter(ids, function(id)
        return room:getCardArea(id) == Card.DiscardPile
      end)
      if #ids > 0 then
        room:obtainCard(player, ids, true, fk.ReasonJustMove, player, bohu.name)
      end
    end
  end,
})

-- once per character: after you cause a character to enter dying, gain 1 shield and 1 max hp
bohu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bohu.name) and data.damage and data.damage.from == player and
      not table.contains(player:getTableMark("tj027__bohu_dying"), target.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj027__bohu_dying", target.id)
    room:changeShield(player, 1)
    if not player.dead then
      room:changeMaxHp(player, 1)
    end
  end,
})

-- AI：出牌阶段开始时与手牌最少的敌人拼点（赢了可转决斗，没赢也拿回两张拼点牌）；
-- 转决斗：最多试三张最不值钱的首牌，各配一张最不值钱的合法第二张，对收益最高的目标使用
bohu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return best and { best } or {}, 1
  end,
})
bohu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local firsts = ai:getEnabledCards()
    ai:sortCards(firsts, "keep_value")
    local best, best_val = nil, 0
    for i = 1, math.min(3, #firsts) do
      ai:selectCard(firsts[i], true)
      local seconds = ai:getEnabledCards()
      table.removeOne(seconds, firsts[i])
      ai:sortCards(seconds, "keep_value")
      if seconds[1] then
        ai:selectCard(seconds[1], true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = targets, card = card }
              end)
              if v > best_val then best, best_val = { { firsts[i], seconds[1] }, targets }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(seconds[1], false)
      end
      ai:selectCard(firsts[i], false)
    end
    return best, best_val
  end,
})

return bohu
