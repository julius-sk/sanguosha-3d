
local binglue = fk.CreateSkill {
  name = "ty_m__binglue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__binglue"] = "兵略",
  [":ty_m__binglue"] = "锁定技，当你发动〖飞军〗时，若目标与你上次发动〖飞军〗指定的目标不相同，则你摸两张牌。",

  ["$ty_m__binglue1"] = "奇略兵速，敌未能料之。",
  ["$ty_m__binglue2"] = "兵略者，明战胜攻取之数，形机之势，诈谲之变。",
}

binglue:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(binglue.name) then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect)
      if e and e.data.who == player and e.data.skill.name == "ty_m__feijun" then
        for _, move in ipairs(data) do
          if move.from ~= player and move.from ~= player:getMark(binglue.name) then
            event:setCostData(self, { extra_data = move.from })
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, binglue.name, event:getCostData(self).extra_data)
    player:drawCards(2, binglue.name)
  end,
})

return binglue
