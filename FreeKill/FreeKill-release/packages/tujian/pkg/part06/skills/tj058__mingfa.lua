-- General: tj058__mouyanghu (谋羊祜)  Skill: tj058__mingfa (明伐)
-- adapted from tenyear/tenyear_huicui/skills/mingfa.lua
local mingfa = fk.CreateSkill {
  name = "tj058__mingfa",
  derived_piles = "tj058__mingfa",
}

Fk:loadTranslationTable{
  ["tj058__mingfa"] = "明伐",
  [":tj058__mingfa"] = "出牌阶段限一次，当你使用【杀】或普通锦囊牌结算结束后，你可以秘密选择一名其他角色并将此牌置于你的武将牌上（至多直到其死亡），然后该角色的下个回合结束时，你视为依次对其使用X次“明伐”牌（X为其手牌数，至多为5且至少为1）并移去“明伐”牌。",

  ["#tj058__mingfa-choose"] = "明伐：将%arg置为“明伐”，选择一名角色，其结束阶段视为对其使用“明伐”牌！",
  ["tj058__mingfa_tar"] = "明伐",
  ["#tj058__mingfa-choose2"] = "明伐：选择对 %dest 使用【%arg】的副目标",

}

mingfa:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(mingfa.name) and player.phase == Player.Play and
      #player:getPile(mingfa.name) == 0 and (data.card.trueName == "slash" or data.card:isCommonTrick()) and
      not data.card.is_passive and not data.card:isVirtual() and
      player.room:getCardArea(data.card) == Card.Processing and
      player:usedSkillTimes(mingfa.name, Player.HistoryPhase) == 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj058__mingfa-choose:::"..data.card:toLogString(),
      skill_name = mingfa.name,
      cancelable = true,
      no_indicate = true,
    })
    if #to > 0 then
      event:setCostData(self, {extra_data = to, no_indicate = true})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).extra_data[1]
    room:addTableMarkIfNeed(to, "tj058__mingfa_tar", player.id)
    player:addToPile(mingfa.name, data.card, true, mingfa.name)
  end,
})

mingfa:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return not target.dead and
      player:hasSkill(mingfa.name) and table.contains(target:getTableMark("tj058__mingfa_tar"), player.id)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, {tos = { target }})
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removeTableMark(target, "tj058__mingfa_tar", player.id)
    local cards = player:getPile(mingfa.name)
    if #cards == 0 then return end
    local card = Fk:getCardById(cards[1])
    --实测桃酒会对自己使用，甚至能使用虚拟的延时锦囊，这里还是直接排除吧……
    if card.trueName == "slash" or card:isCommonTrick() then
      local card_name = card.name
      local x = math.min(math.max(target:getHandcardNum(), 1), 5)
      local extra_data = { bypass_distances = true, bypass_times = true }
      for _ = 1, x, 1 do
        if player.dead or target.dead then break end
        card = Fk:cloneCard(card_name)
        card.skillName = mingfa.name
        if not player:canUseTo(card, target, extra_data) then
          break
        end
        local tos = { target }
        local n = card.skill:getMinTargetNum(player)
        if n == 2 then
          local sub_tos = table.filter(room.alive_players, function (p)
            return card.skill:targetFilter(player, p, tos, {}, card, extra_data)
          end)
          if #sub_tos > 0 then
            local sub_to = room:askToChoosePlayers(player, {
              min_num = 1,
              max_num = 1,
              targets = sub_tos,
              skill_name = mingfa.name,
              prompt = "#tj058__mingfa-choose2::" .. target.id .. ":" .. card_name,
              cancelable = false,
            })
            table.insert(tos, sub_to[1])
          else
            break
          end
        end
        room:useCard{
          card = card,
          from = player,
          tos = tos,
          extraUse = true,
        }
      end
    end
    cards = player:getPile(mingfa.name)
    if #cards > 0 then
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, mingfa.name, nil, true, player)
    end
  end
})

mingfa:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return player == target
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("tj058__mingfa_tar")
    room:setPlayerMark(player, "tj058__mingfa_tar", 0)
    local cards = {}
    for _, p in ipairs(room.alive_players) do
      room:removeTableMark(p, "tj058__mingfa_tar", player.id)
      if table.contains(mark, p.id) then
        table.insertTable(cards, p:getPile(mingfa.name))
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, mingfa.name, nil, true)
    end
  end
})

mingfa:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room.alive_players) do
    room:removeTableMark(p, "tj058__mingfa_tar", player.id)
  end
end)

-- AI (batch3): store harmful cards (slash/damage/dismantle/snatch) against the enemy with most hand cards.
mingfa:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):startsWith("#tj058__mingfa-choose2") then
      for _, p in ipairs(targets) do
        if ai:isEnemy(p) then return { p }, 1 end
      end
      return { targets[1] }, 0
    end
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use and use.data.card
    if card and not (card.is_damage_card or card.trueName == "dismantlement" or card.trueName == "snatch") then
      return {}, 0
    end
    local best, n = nil, -1
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and p:getHandcardNum() > n then best, n = p, p:getHandcardNum() end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return mingfa
