
local sheshi = fk.CreateSkill {
  name = "mini__sheshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__sheshi"] = "涉势",
  [":mini__sheshi"] = "锁定技，一名角色的出牌阶段结束时，若其此阶段造成过伤害，你须选择一项："..
  "1.使用一张无距离限制的牌（仅可指定体力值最大的角色或当前阶段角色为目标）；2.随机获得一张仅可以自己为目标的牌，将手牌数弃至体力上限。",

  ["#mini__sheshi-use"] = "涉势：使用一张牌，或点“取消”随机获得一张牌",

  ["$mini__sheshi1"] = "你们的不正行为，我会动用一切手段阻止！",
  ["$mini__sheshi2"] = "如若再执迷不悟，那就小心我的火力打击。",
}

sheshi:addEffect(fk.EventPhaseEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Play and player:hasSkill(sheshi.name) and
      #player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == target
      end, Player.HistoryPhase) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return table.every(room.alive_players, function (q)
        return p.hp >= q.hp
      end)
    end)
    table.insertIfNeed(targets, target)
    local use = room:askToPlayCard(player, {
      pattern = ".",
      skill_name = sheshi.name,
      prompt = "#mini__sheshi-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        bypass_distances = true,
        extraUse = true,
        exclusive_targets = table.map(targets, Util.IdMapper),
      },
    })
    if use then
    else
      local cards = table.filter(room.draw_pile, function (id)
        return player:canUseTo(Fk:getCardById(id), player, { bypass_times = true })
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, sheshi.name, nil, false, player)
        local n = player:getHandcardNum() - player.maxHp
        if n > 0 then
          room:askToDiscard(player, {
            min_num = n,
            max_num = n,
            include_equip = false,
            skill_name = sheshi.name,
            cancelable = false,
          })
        end
      end
    end
  end,
})

return sheshi
