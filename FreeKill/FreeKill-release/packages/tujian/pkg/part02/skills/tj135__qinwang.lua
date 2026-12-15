-- General: 谋刘谌 (tj135__mouliuchen) / Skill: 勤王 (tj135__qinwang)
-- adapted from tenyear/tenyear_ex/skills/qinwang.lua (rewritten: you take the slashes, chosen targets)
local qinwang = fk.CreateSkill {
  name = "tj135__qinwang",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj135__qinwang"] = "勤王",
  [":tj135__qinwang"] = "主公技，出牌阶段限一次，你选择任意数量的其他蜀势力角色，各获得他们手牌中的一张【杀】（没有则不给，以此法获得的【杀】本回合不会被“战绝”使用），然后你可以选择其中任意失去【杀】的角色各摸一张牌。",

  ["#tj135__qinwang"] = "勤王：选择任意名其他蜀势力角色，获得他们手牌中的各一张【杀】，然后可以令其中失去【杀】的角色各摸一张牌",
  ["#tj135__qinwang-draw"] = "勤王：你可以令其中任意名角色各摸一张牌",
  ["@@tj135__qinwang-inhand-turn"] = "勤王",
}

qinwang:addEffect("active", {
  anim_type = "support",
  prompt = "#tj135__qinwang",
  can_use = function(self, player)
    return player:usedSkillTimes(qinwang.name, Player.HistoryPhase) == 0
  end,
  card_num = 0,
  min_target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return to_select ~= player and to_select.kingdom == "shu"
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = table.simpleClone(effect.tos)
    room:sortByAction(tos)
    local loyal = {}
    for _, p in ipairs(tos) do
      if player.dead then return end
      if not p.dead then
        local slashes = table.filter(p:getCardIds("h"), function (id)
          return Fk:getCardById(id).trueName == "slash"
        end)
        if #slashes > 0 then
          local id = table.random(slashes)
          room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, qinwang.name, nil, true, player,
            "@@tj135__qinwang-inhand-turn")
          table.insert(loyal, p)
        end
      end
    end
    loyal = table.filter(loyal, function (p) return not p.dead end)
    if player.dead or #loyal == 0 then return end
    local draws = room:askToChoosePlayers(player, {
      targets = loyal,
      min_num = 1,
      max_num = #loyal,
      prompt = "#tj135__qinwang-draw",
      skill_name = qinwang.name,
      cancelable = true,
    })
    room:sortByAction(draws)
    for _, p in ipairs(draws) do
      if not p.dead then
        p:drawCards(1, qinwang.name)
      end
    end
  end,
})

-- AI: take a 【杀】 from Shu enemies (pure gain) and from Shu friends with spare cards (they draw it back)
qinwang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local tos = table.filter(ai:getEnabledTargets(), function(p)
      return (ai:isEnemy(p) and p:getHandcardNum() > 0) or (ai:isFriend(p) and p:getHandcardNum() >= 2)
    end)
    if #tos > 0 then return { {}, tos }, 30 * #tos end
  end,
})
-- AI: only friends draw back
qinwang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end), 1
  end,
})

return qinwang
