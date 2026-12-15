-- General: 陈珪 (tj335__chengui) / Skill: 营图 (tj335__yingtu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yingtu.lua (FreeKill community package, GPL-3.0)
local tj335__yingtu = fk.CreateSkill {
  name = "tj335__yingtu",
}

Fk:loadTranslationTable{
  ["tj335__yingtu"] = "营图",
  [":tj335__yingtu"] = "每个回合限X+1次，你的上家或下家于摸牌阶段外非因此法获得牌后，你可以获得其一张牌，然后交给下家或上家一张牌。若你给的牌是装备牌，其使用之。(X为你损失的体力值）",

  ["#tj335__yingtu-invoke"] = "营图：你可以获得 %dest 的一张牌",
  ["#tj335__yingtu-invoke-multi"] = "营图：你可以获得上家或下家的一张牌",
  ["#tj335__yingtu-choose"] = "营图：选择一张牌交给 %dest，若为装备牌则其使用之",

}

tj335__yingtu:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj335__yingtu.name) and player:usedSkillTimes(tj335__yingtu.name, Player.HistoryTurn) < player:getLostHp() + 1 then
      for _, move in ipairs(data) do
        if move.to ~= nil and move.toArea == Card.PlayerHand and move.skillName ~= tj335__yingtu.name then
          if move.to.phase ~= Player.Draw and
            (move.to:getNextAlive() == player or player:getNextAlive() == move.to) and
            not move.to:isNude() and not move.to.dead then
            return true
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = {}
    for _, move in ipairs(data) do
      if move.to ~= nil and move.toArea == Card.PlayerHand and move.skillName ~= tj335__yingtu.name then
        if move.to.phase ~= Player.Draw and
          (move.to:getNextAlive() == player or player:getNextAlive() == move.to) and
          not move.to:isNude() and not move.to.dead then
          table.insertIfNeed(targets, move.to)
        end
      end
    end
    if #targets == 1 then
      if room:askToSkillInvoke(player, {
        skill_name = tj335__yingtu.name,
        prompt = "#tj335__yingtu-invoke::"..targets[1].id,
      }) then
        event:setCostData(self, {tos = targets})
        return true
      end
    elseif #targets > 1 then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj335__yingtu-invoke-multi",
        skill_name = tj335__yingtu.name,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = event:getCostData(self).tos[1]
    local lastplayer = (player:getNextAlive() == from)
    local card = room:askToChooseCard(player, {
      target = from,
      flag = "he",
      skill_name = tj335__yingtu.name,
    })
    room:obtainCard(player, card, false, fk.ReasonPrey, player, tj335__yingtu.name)
    if player.dead or player:isNude() then return end
    local to = player:getNextAlive()
    if lastplayer then
      to = player:getLastAlive()
    end
    if to == nil or to == player then return end
    local id = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj335__yingtu.name,
      prompt = "#tj335__yingtu-choose::"..to.id,
      cancelable = false,
    })[1]
    room:obtainCard(to, id, false, fk.ReasonGive, player, tj335__yingtu.name)
    card = Fk:getCardById(id)
    if card.type == Card.TypeEquip and not to.dead and table.contains(to:getCardIds("h"), id) and
      to:canUseTo(card, to) then
      room:useCard({
        from = to,
        tos = {to},
        card = card,
      })
    end
  end,
})

-- AI：拿 from 一张牌再给另一侧邻家一张。从敌人处拿，或从非队友处拿再给队友时才发动；
-- 给牌时：给队友优先给装备（其会直接装上），给敌人给最不值钱的非装备牌
local function yingtuOther(player, from)
  if player:getNextAlive() == from then return player:getLastAlive() end
  return player:getNextAlive()
end
local function yingtuGood(ai, from)
  local to = yingtuOther(ai.player, from)
  return ai:isEnemy(from) or (to ~= ai.player and ai:isFriend(to) and not ai:isFriend(from))
end
tj335__yingtu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local from = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]) or 0)
    return from ~= nil and yingtuGood(ai, from)
  end,
})
tj335__yingtu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local p = table.find(targets, function(q) return ai:isEnemy(q) end) or
      table.find(targets, function(q) return yingtuGood(ai, q) end)
    if p then return { p }, 1 end
    return {}, 0
  end,
})
tj335__yingtu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]) or 0)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if to and ai:isFriend(to) then
      local equip = table.find(cards, function(id) return Fk:getCardById(id).type == Card.TypeEquip end)
      return { equip or cards[1] }, 1
    end
    local plain = table.find(cards, function(id) return Fk:getCardById(id).type ~= Card.TypeEquip end)
    return { plain or cards[1] }, 1
  end,
})

return tj335__yingtu
