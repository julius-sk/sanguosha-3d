
local jieming = fk.CreateSkill{
  name = "wzzz__jieming",
}

Fk:loadTranslationTable{
  ["wzzz__jieming"] = "节命",
  [":wzzz__jieming"] = "当你受到1点伤害后，你可以令一名角色将手牌摸至X张。"..
  "当你死亡时，你可以令一名角色摸X张牌，然后令其将手牌弃置至X张（X为其体力上限且至多为5）。",

  ["#wzzz__jieming-draw"] = "节命：你可以令一名角色摸牌至体力上限",
  ["#wzzz__jieming-choose"] = "节命：你可以令一名角色摸体力上限张牌并弃牌",

  ["$wzzz__jieming1"] = "士者，自当有气节。",
  ["$wzzz__jieming2"] = "士，自当建功立业，节气为先。",
}

jieming:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieming.name)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__jieming-draw",
      skill_name = jieming.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    local num = math.min(to.maxHp, 5) - to:getHandcardNum()
    if num > 0 then
      to:drawCards(num, jieming.name)
    end
  end,
})

jieming:addEffect(fk.Death, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieming.name, false, true)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__jieming-choose",
      skill_name = jieming.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    to:drawCards(math.min(to.maxHp, 5), jieming.name)
    if to.dead then return false end
    local x = to:getHandcardNum() - math.min(to.maxHp, 5)
    if x > 0 then
      player.room:askToDiscard(to, {
        min_num = x,
        max_num = x,
        include_equip = false,
        skill_name = jieming.name,
        cancelable = false,
      })
    end
  end,
})

return jieming