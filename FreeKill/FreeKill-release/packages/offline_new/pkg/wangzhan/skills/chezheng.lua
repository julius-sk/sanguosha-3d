
local chezheng = fk.CreateSkill{
  name = "wzzz__chezheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__chezheng"] = "掣政",
  [":wzzz__chezheng"] = "锁定技，出牌阶段，当你对攻击范围内不包含你的角色造成伤害时，防止之；"..
  "出牌阶段结束时，你弃置其中一名角色的一张牌，然后摸Y张牌（Y为攻击范围内不包含你的其他角色数且至多为2）。",

  ["#wzzz__chezheng-choose"] = "掣政：选择攻击范围内不包含你的一名角色，弃置其一张牌",

  ["$wzzz__chezheng1"] = "防人之心不可无。",
  ["$wzzz__chezheng2"] = "害人之心不可有。",
}

chezheng:addEffect(fk.DetermineDamageCaused, {
  anim_type = "negative",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chezheng.name) and player.phase == Player.Play and
      not data.to:inMyAttackRange(player)
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})
chezheng:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chezheng.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p:inMyAttackRange(player) and not p:isNude()
    end)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = chezheng.name,
        prompt = "#wzzz__chezheng-choose",
        cancelable = false,
      })[1]
      if to == player then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = chezheng.name,
          cancelable = false,
        })
      else
        local card = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = chezheng.name,
        })
        room:throwCard(card, chezheng.name, to, player)
      end
      if player.dead then return end
    end
    local n = #table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:inMyAttackRange(player)
    end)
    n = math.min(n, 2)
    if n > 0 then
      player:drawCards(n, chezheng.name)
    end
  end,
})

return chezheng
