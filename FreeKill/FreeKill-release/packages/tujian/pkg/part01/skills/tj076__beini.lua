-- General: tj076__jiachong (贾充)  Skill: tj076__beini (悖逆)
-- adapted from tenyear/pkg/tenyear_huicui/skills/beini.lua (GPL-3.0)
local beini = fk.CreateSkill {
  name = "tj076__beini",
}

Fk:loadTranslationTable{
  ["tj076__beini"] = "悖逆",
  [":tj076__beini"] = "出牌阶段限一次，你可以将手牌摸至或弃置至体力上限，选择两名角色，令这两名角色本回合非锁定技失效并令前者视为对后者使用一张【杀】。",

  ["#tj076__beini"] = "悖逆：你可以将手牌调整至体力上限，然后视为一名角色对另一名角色使用【杀】",
  ["#tj076__beini-choose"] = "悖逆：选择两名角色，视为前者对后者使用【杀】，这些角色本回合非锁定技失效",
  ["@@tj076__beini-turn"] = "悖逆",

}

beini:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj076__beini",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(beini.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = player:getHandcardNum() - player.maxHp
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = beini.name,
        cancelable = false
      })
    else
      player:drawCards(-n, beini.name)
    end
    if player.dead or #room.alive_players < 2 then return end
    local targets = room:askToChoosePlayers(player, {
      min_num = 2,
      max_num = 2,
      prompt = "#tj076__beini-choose",
      skill_name = beini.name,
      targets = room.alive_players,
      cancelable = false,
      no_indicate = true,
    })
    if #targets == 2 then
      room:doIndicate(player, {targets[1]})
      room:setPlayerMark(targets[1], "@@tj076__beini-turn", 1)
      room:setPlayerMark(targets[2], "@@tj076__beini-turn", 1)
      room:addPlayerMark(targets[1], MarkEnum.UncompulsoryInvalidity .. "-turn")
      room:addPlayerMark(targets[2], MarkEnum.UncompulsoryInvalidity .. "-turn")
      room:useVirtualCard("slash", nil, targets[1], targets[2], beini.name, true)
    end
  end,
})

-- AI: a friend (myself if none) slashes the weakest enemy. Used when the hand adjustment costs at most one card.
local function beiniPair(ai)
  local attacker, victim
  for _, p in ipairs(ai.room.alive_players) do
    if p ~= ai.player and ai:isFriend(p) and attacker == nil then attacker = p end
    if ai:isEnemy(p) and (victim == nil or p.hp < victim.hp) then victim = p end
  end
  return attacker or ai.player, victim
end
beini:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local n = ai.player:getHandcardNum() - ai.player.maxHp
    local _, victim = beiniPair(ai)
    if n > 1 or victim == nil then return nil end
    return { {}, {} }, 100 - 30 * n
  end,
})
beini:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local attacker, victim = beiniPair(ai)
    if victim == nil or victim == attacker then
      local ts = ai:getEnabledTargets()
      return { ts[1], ts[2] }, 0
    end
    return { attacker, victim }, 1
  end,
})

return beini
