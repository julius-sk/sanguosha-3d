-- 甘夫人 (tj114__ganfuren) / 皇思 (tj114__huangsi)
-- original

local tj114__huangsi = fk.CreateSkill {
  name = "tj114__huangsi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj114__huangsi"] = "皇思",
  [":tj114__huangsi"] = "限定技，当你进入濒死状态时，你可以弃置所有手牌（无牌则不弃）并将体力回复至1点，然后令一名角色摸X+2张牌（X为你以此法弃置的牌数）。",

  ["#tj114__huangsi-invoke"] = "皇思：你可以弃置所有手牌并将体力回复至1点，然后令一名角色摸X+2张牌（X为弃置的牌数）",
  ["#tj114__huangsi-choose"] = "皇思：令一名角色摸%arg张牌",
}

tj114__huangsi:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj114__huangsi.name) and
      player:usedSkillTimes(tj114__huangsi.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj114__huangsi.name,
      prompt = "#tj114__huangsi-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- only cards that can actually be discarded count
    local cards = table.filter(player:getCardIds("h"), function(id)
      return not player:prohibitDiscard(id)
    end)
    local n = #cards
    if n > 0 then
      room:throwCard(cards, tj114__huangsi.name, player, player)
    end
    if player.dead then return end
    if player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = tj114__huangsi.name,
      }
    end
    if player.dead then return end
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj114__huangsi-choose:::" .. (n + 2),
      skill_name = tj114__huangsi.name,
      cancelable = false,
    })
    if #to > 0 then
      to[1]:drawCards(n + 2, tj114__huangsi.name)
    end
  end,
})

-- AI：濒死时总是发动（回到 1 血）；摸牌的人选自己——弃 X 摸 X+2，手里多两张牌保命。
tj114__huangsi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj114__huangsi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return { ai.player }, 1
  end,
})

return tj114__huangsi
