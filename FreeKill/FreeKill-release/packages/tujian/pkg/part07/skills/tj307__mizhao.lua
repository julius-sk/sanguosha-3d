-- General: 刘协 (tj307__liuxie) / Skill: 密诏 (tj307__mizhao)
-- adapted from sp/pkg/sp/skills/mizhao.lua (FreeKill community package, GPL-3.0)
local tj307__mizhao = fk.CreateSkill {
  name = "tj307__mizhao",
}

Fk:loadTranslationTable {
  ["tj307__mizhao"] = "密诏",
  [":tj307__mizhao"] = "出牌阶段限一次，你可以将任意张手牌交给一名其他角色，然后令其与另一名角色拼点，拼点赢的角色视为对拼点没赢的角色使用一张【杀】。",

  ["#tj307__mizhao"] = "密诏：将任意张手牌交给一名其他角色，令其与另一名角色拼点",
  ["#tj307__mizhao-choose"] = "密诏：选择与 %dest 拼点的角色，赢者视为对没赢者使用【杀】",

}

tj307__mizhao:addEffect("active", {
  anim_type = "control",
  prompt = "#tj307__mizhao",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(tj307__mizhao.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:obtainCard(target, effect.cards, false, fk.ReasonGive, player, tj307__mizhao.name)
    if player.dead or target.dead or target:isKongcheng() then return end
    local targets = table.filter(room.alive_players, function(p)
      return target:canPindian(p) and p ~= target
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      skill_name = tj307__mizhao.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj307__mizhao-choose::"..target.id,
      cancelable = false,
    })[1]
    local pindian = target:pindian({to}, tj307__mizhao.name)
    if pindian.results[to].winner then
      local winner, loser
      if pindian.results[to].winner == target then
        winner = target
        loser = to
      else
        winner = to
        loser = target
      end
      if loser.dead then return end
      room:useVirtualCard("slash", nil, winner, loser, tj307__mizhao.name)
    end
  end
})

-- AI (batch3): give the highest-number hand card to the friend with most hand cards, who then 拼点s the enemy with the
-- fewest hand cards.
tj307__mizhao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if player:getHandcardNum() < 2 then return nil end
    local friend
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isFriend(p) and (not friend or p:getHandcardNum() > friend:getHandcardNum()) then friend = p end
    end
    if not friend or not table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end) then return nil end
    local cards = table.simpleClone(player:getCardIds("h"))
    table.sort(cards, function(a, b) return Fk:getCardById(a).number > Fk:getCardById(b).number end)
    return { { cards[1] }, { friend } }, 80
  end,
})
tj307__mizhao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai:getEnabledTargets()[1] }, 1
  end,
})

return tj307__mizhao
