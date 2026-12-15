
local xuehen = fk.CreateSkill{
  name = "ty_m__xuehen",
}

Fk:loadTranslationTable{
  ["ty_m__xuehen"] = "雪恨",
  [":ty_m__xuehen"] = "出牌阶段限一次，你可以弃置一张红色牌，选择至多X名角色（X为你已损失的体力值且至少为1），然后你横置这些角色，"..
  "并对其中一名角色造成1点火焰伤害。若有角色因此进入濒死状态，你摸一张牌。",

  ["$ty_m__xuehen1"] = "",
  ["$ty_m__xuehen2"] = "",
}

xuehen:addEffect("active", {
  anim_type = "offensive",
  prompt = function (self, player)
    return "#ol__xuehen:::"..math.max(1, player:getLostHp())
  end,
  card_num = 1,
  min_target_num = 1,
  max_target_num = function (self, player)
    return math.max(1, player:getLostHp())
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(xuehen.name, Player.HistoryTurn) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).color == Card.Red and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected < math.max(1, player:getLostHp())
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    room:throwCard(effect.cards, xuehen.name, player, player)
    for _, p in ipairs(targets) do
      if not p.dead and not p.chained then
        p:setChainState(true)
      end
    end
    targets = table.filter(targets, function(p)
      return not p.dead
    end)
    if #targets == 0 or player.dead then return end
    local to = targets[1]
    if #targets > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = xuehen.name,
        prompt = "#ol__xuehen-choose",
        cancelable = false,
      })[1]
    end
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = xuehen.name,
      damageType = fk.FireDamage,
    }
    if player:getMark("ty_m__xuehen-phase") > 0 then
      room:setPlayerMark(player, "ty_m__xuehen-phase", 0)
      player:drawCards(1, xuehen.name)
    end
  end,
})

xuehen:addEffect(fk.EnterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.damage and data.damage.skillName == xuehen.name and not player.dead then
      local skill_effect = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect)
      return skill_effect and skill_effect.data.who == player
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "ty_m__xuehen-phase", 1)
  end,
})

return xuehen
