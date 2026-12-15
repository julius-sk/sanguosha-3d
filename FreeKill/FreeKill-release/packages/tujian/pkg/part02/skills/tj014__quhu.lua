-- General: 界荀彧 (tj014__jiexunyu) / Skill: 驱虎 (tj014__quhu)
-- adapted from shzl/pkg/fire/skills/quhu.lua (FreeKill community package, GPL-3.0)
local quhu = fk.CreateSkill({
  name = "tj014__quhu",
})

Fk:loadTranslationTable{
  ["tj014__quhu"] = "驱虎",
  [":tj014__quhu"] = "出牌阶段限一次，你可以与一名体力值大于等于你的角色拼点。若你：赢，其对其攻击范围内你指定的另一名角色造成1点伤害；没赢，其对你造成1点伤害。",

  ["#tj014__quhu"] = "驱虎：与一名角色拼点，若赢，其对你指定的角色造成伤害，若没赢，其对你造成伤害",
  ["#tj014__quhu-choose"] = "驱虎：选择其攻击范围内的一名角色，其对此角色造成1点伤害",

}

quhu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj014__quhu",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(quhu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:canPindian(to_select) and to_select.hp >= player.hp
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({target}, quhu.name)
    if player.dead or target.dead then return end
    if pindian.results[target].winner == player then
      local targets = table.filter(room.alive_players, function (p)
        return target:inMyAttackRange(p)
      end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = quhu.name,
        prompt = "#tj014__quhu-choose",
        cancelable = false,
      })
      room:damage{
        from = target,
        to = tos[1],
        damage = 1,
        skillName = quhu.name,
      }
    else
      room:damage{
        from = target,
        to = player,
        damage = 1,
        skillName = quhu.name,
      }
    end
  end,
})

-- AI: 手里有 J 以上的牌才拼点；优先拼敌人，且其攻击范围内要有其他敌人可被伤害；赢后让其打体力最低的敌人
quhu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if not table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).number >= 11 end) then return nil end
    local best, best_val = nil, 0
    for _, t in ipairs(ai:getEnabledTargets()) do
      local victim = table.find(ai.room.alive_players, function(p)
        return p ~= t and ai:isEnemy(p) and t:inMyAttackRange(p)
      end)
      if victim then
        local v = ai:isEnemy(t) and 60 or 30
        if v > best_val then best, best_val = t, v end
      end
    end
    if best then return { {}, { best } }, best_val end
  end,
})
quhu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local pick
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not pick or p.hp < pick.hp) then pick = p end
    end
    if not pick then
      -- 只剩自己人：挑体力最多的
      for _, p in ipairs(targets) do
        if not pick or p.hp > pick.hp then pick = p end
      end
    end
    return { pick }, 1
  end,
})

return quhu
