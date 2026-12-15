
local ninge = fk.CreateSkill{
  name = "wzzz__ninge",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__ninge"] = "狞恶",
  [":wzzz__ninge"] = "锁定技，当一名角色于每回合第二次受到伤害后，若其为你或伤害来源为你，你摸一张牌并弃置其区域里的一张牌。",

  ["#wzzz__ninge-discard"] = "狞恶：弃置 %dest 一张牌",

  ["$wzzz__ninge1"] = "",
  ["$wzzz__ninge2"] = "",
}

ninge:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(ninge.name) and (target == player or data.from == player) then
      local events = player.room.logic:getActualDamageEvents(2, function(e)
        return e.data.to == target
      end)
      return #events > 1 and events[2].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player, { target })
    player:drawCards(1, ninge.name)
    if not player.dead and not target.dead and not target:isNude() then
      if target == player then
        local ids = table.filter(player:getCardIds("hej"), function (id)
          return not player:prohibitDiscard(id)
        end)
        ids = room:askToCards(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = ninge.name,
          pattern = tostring(Exppattern{ id = ids }),
          cancelable = false,
          expand_pile = player:getCardIds("j"),
          prompt = "#wzzz__ninge-discard::"..player.id,
        })
        room:throwCard(ids, ninge.name, player, player)
      else
        local id = room:askToChooseCard(player, {
          target = target,
          flag = "hej",
          skill_name = ninge.name,
          prompt = "#wzzz__ninge-discard::"..target.id,
        })
        room:throwCard(id, ninge.name, target, player)
      end
    end
  end,
})

return ninge