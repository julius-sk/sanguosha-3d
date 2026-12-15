
local zhenfeng = fk.CreateSkill {
  name = "ofl_shi__zhenfeng",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["ofl_shi__zhenfeng"] = "振锋",
  [":ofl_shi__zhenfeng"] = "限定技，每个回合结束时，你可以回复所有体力，然后视为使用所有你本回合使用过的牌（目标不变）。",

  ["#ofl_shi__zhenfeng-invoke"] = "振锋：你可以回复所有体力，视为对原目标使用你本回合使用过的所有牌！",

  ["$ofl_shi__zhenfeng1"] = "",
  ["$ofl_shi__zhenfeng2"] = "",
}

zhenfeng:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenfeng.name) and
      player:usedSkillTimes(zhenfeng.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhenfeng.name,
      prompt = "#ofl_shi__zhenfeng-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isWounded() then
      room:recover {
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = zhenfeng.name,
      }
      if player.dead then return end
    end
    local dat = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      if e.data.from == player and not e.data.card.is_passive and
        e.data.card.type ~= Card.TypeEquip and e.data.card.sub_type ~= Card.SubtypeDelayedTrick then
        table.insert(dat, { e.data.card, e.data.tos, e.data.subTos })
      end
    end, Player.HistoryTurn)
    for _, info in ipairs(dat) do
      local card, tos, subTos = table.unpack(info)
      tos = table.filter(tos, function (p)
        return not p.dead
      end)
      if #tos > 0 then
        room:sortByAction(tos)
        room:useCard{
          from = player,
          tos = tos,
          subTos = subTos,
          card = card,
          extraUse = true,
        }
        if player.dead then return end
      end
    end
  end,
})

return zhenfeng
