local wd__shehuang = fk.CreateSkill {
  name = "wd__shehuang"
}

Fk:loadTranslationTable{
  ['wd__shehuang'] = '舌簧',
  ['#wd__shehuang-invoke'] = '舌簧：你可以与 %dest 点，若赢，你指定一名角色为其本回合使用牌的额外目标',
  ['#wd__shehuang-choose'] = '舌簧：选择一名角色， %dest 本回合使用牌均额外指定该角色为目标',
  ['@@wd__shehuang-turn'] = '舌簧',
  [':wd__shehuang'] = '其他角色出牌阶段开始时，你可以与其拼点：若你赢，你选择一名角色，此回合内当前回合角色每次使用牌均选择该角色为额外目标。',
}

wd__shehuang:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player)
    return player:hasSkill(wd__shehuang.name) and target ~= player and target.phase == Player.Play
      and player:canPindian(target)
  end,
  on_cost = function(self, event, target, player)
    if player.room:askToSkillInvoke(player, { skill_name = wd__shehuang.name, prompt = "#wd__shehuang-invoke::" .. target.id }) then
      event:setCostData(wd__shehuang, {tos = {target.id}})
      return true
    end
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    local pindian = player:pindian({target}, wd__shehuang.name)
    if pindian.results[target.id].winner == player and not target.dead then
      local targets = table.map(room.alive_players, Util.IdMapper)
      local to = room:askToChoosePlayers(player, { 
        min_num = 1,
        max_num = 1,
        prompt = "#wd__shehuang-choose::" .. target.id,
        skill_name = wd__shehuang.name,
        cancelable = false
      })
      to = room:getPlayerById(to[1])
      room:setPlayerMark(to, "@@wd__shehuang-turn", 1)
    end
  end
})

wd__shehuang:addEffect(fk.TargetSpecifying, {
  name = "#wd__shehuang_trigger",
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase ~= Player.NotActive
      and (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
      and table.find(player.room.alive_players, function(p)
        return p:getMark("@@wd__shehuang-turn") > 0 and not table.contains(AimGroup:getAllTargets(data.tos), p.id) end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@@wd__shehuang-turn") > 0 and not table.contains(AimGroup:getAllTargets(data.tos), p.id)
        and not player:isProhibited(p, data.card) then
        if p == player then
          if data.card.skill:targetFilter(player.id, {}, {}, data.card, nil, player) then
            TargetGroup:pushTargets(data.targetGroup, p.id)
          end
        else
          room:doIndicate(player.id, {p.id})
          TargetGroup:pushTargets(data.targetGroup, p.id)
        end
      end
    end
  end,
})

return wd__shehuang
