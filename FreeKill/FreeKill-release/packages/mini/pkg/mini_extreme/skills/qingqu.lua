local qingqu = fk.CreateSkill {
  name = "mini__qingqu",
}

Fk:loadTranslationTable{
  ["mini__qingqu"] = "勍躯",
  [":mini__qingqu"] = "每回合限一次，当你进入濒死状态时，你可以进行一次判定，若结果花色与当前回合角色本回合使用过的牌花色均不同，"..
  "你回复1点体力。",

  ["$mini__qingqu1"] = "双戟饮血，勍躯弥壮！",
  ["$mini__qingqu2"] = "挟敌而战，汝等谁敢近前！",
}

qingqu:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingqu.name) and
      player:usedSkillTimes(qingqu.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { "spade", "heart", "club", "diamond" }
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == room:getCurrent() then
        table.removeOne(suits, use.card:getSuitString())
      end
    end, Player.HistoryTurn)
    local judge = {
      who = player,
      reason = qingqu.name,
      pattern = ".|.|"..table.concat(suits, ","),
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = qingqu.name,
      }
    end
  end,
})

return qingqu
