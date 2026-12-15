
local guiren = fk.CreateSkill {
  name = "guiren",
}

Fk:loadTranslationTable{
  ["guiren"] = "归刃",
  [":guiren"] = "你造成伤害后，本阶段你使用牌无次数限制，然后你和一名角色依次摸一张牌。",

  ["#guiren-choose"] = "归刃：选择一名角色，你与其依次摸一张牌",
}

guiren:addEffect(fk.Damage, {
  anim_type = "drawcard",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "guiren-phase", 1)
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#guiren-choose",
      skill_name = guiren.name,
      cancelable = false,
    })[1]
    player:drawCards(1, guiren.name)
    if not to.dead then
      to:drawCards(1, guiren.name)
    end
  end,
})

guiren:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("guiren-phase") > 0 and card
  end,
})

return guiren
