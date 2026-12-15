-- General: 张道陵 (tj329__zhangdaoling)
-- Skill: 天师 (tj329__tianshi)
-- original
local tianshi = fk.CreateSkill {
  name = "tj329__tianshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj329__tianshi"] = "天师",
  [":tj329__tianshi"] = "锁定技，摸牌阶段，若你的手牌不为全场最多，你放弃摸牌，选择与一名手牌数大于你的角色交换手牌，然后其本回合不能成为你使用牌的目标。",

  ["#tj329__tianshi-choose"] = "天师：请选择一名手牌数大于你的角色，与其交换手牌",
  ["@@tj329__tianshi-turn"] = "天师",
}

tianshi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianshi.name) and player.phase == Player.Draw and
      not data.phase_end and
      table.find(player.room.alive_players, function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end) ~= nil
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    local targets = table.filter(room.alive_players, function (p)
      return p:getHandcardNum() > player:getHandcardNum()
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = tianshi.name,
      prompt = "#tj329__tianshi-choose",
      cancelable = false,
    })
    local to = #tos > 0 and tos[1] or table.random(targets)
    room:doIndicate(player, { to })
    room:swapAllCards(player, { player, to }, tianshi.name)
    if not to.dead and not player.dead then
      room:addTableMarkIfNeed(to, "tj329__tianshi_from-turn", player.id)
      room:setPlayerMark(to, "@@tj329__tianshi-turn", 1)
    end
  end,
})

tianshi:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and to and card and table.contains(to:getTableMark("tj329__tianshi_from-turn"), from.id)
  end,
})

-- AI：和手牌最多的敌人换牌；没有敌人可选时和手牌最多的角色换。
tianshi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets, best, any = ai:getEnabledTargets(), nil, nil
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
      if not any or p:getHandcardNum() > any:getHandcardNum() then any = p end
    end
    best = best or any
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tianshi
