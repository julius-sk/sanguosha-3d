
local gongao = fk.CreateSkill {
  name = "ty_m__gongao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__gongao"] = "功獒",
  [":ty_m__gongao"] = "锁定技，每当一名角色第一次进入濒死状态时，你增加1点体力上限，然后回复1点体力并摸一张牌。",

  ["$ty_m__gongao1"] = "百战余生者，唯我大魏虎贲。",
  ["$ty_m__gongao2"] = "大魏凭武立国，当以骨血为饲。",
}

gongao:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(gongao.name) and
      not table.contains(player:getTableMark(gongao.name), target.id) then
      player.room:addTableMark(player, gongao.name, target.id)
      local dying_events =  player.room.logic:getEventsOfScope(GameEvent.Dying, 1, function (e)
        return e.data.who == target
      end, Player.HistoryGame)
      return #dying_events == 1 and dying_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    room:recover{
      num = 1,
      who = player,
      recoverBy = player,
      skillName = gongao.name,
    }
    if player.dead then return end
    player:drawCards(1, gongao.name)
  end,
})

return gongao
