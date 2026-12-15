
local tianming = fk.CreateSkill {
  name = "wzzz__tianming",
}

Fk:loadTranslationTable {
  ["wzzz__tianming"] = "天命",
  [":wzzz__tianming"] = "当你成为【杀】的目标后，你可以弃置两张牌并摸两张牌（不足则全弃，无牌则不弃）；"..
  "然后你可以令全场除你以外体力值唯一最大的角色也如此做。",

  ["#wzzz__tianming-invoke"] = "天命：你可以弃置两张牌并摸两张牌（不足则全弃，无牌则不弃）",
  ["#wzzz__tianming-ask"] = "天命：是否令 %dest 也发动“天命”？",

  ["$wzzz__tianming1"] = "皇汉国祚，千年不息！",
  ["$wzzz__tianming2"] = "朕乃大汉皇帝，天命之子！",
}

tianming:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianming.name) and data.card.trueName == "slash"
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getCardIds("he"), function(id)
      return not player:prohibitDiscard(id)
    end)
    if #ids <= 2 then
      if room:askToSkillInvoke(player, {
        skill_name = tianming.name,
        prompt = "#tianming-invoke"
      }) then
        event:setCostData(self, { cards = ids })
        return true
      end
    else
      local cards = room:askToDiscard(player, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tianming.name,
        cancelable = true,
        prompt = "#tianming-invoke",
        skip = true,
      })
      if #cards > 0 then
        event:setCostData(self, { cards = cards })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #event:getCostData(self).cards > 0 then
      room:throwCard(event:getCostData(self).cards, tianming.name, player, player)
    end
    if not player.dead then
      player:drawCards(2, tianming.name)
    end
    local to = table.filter(room.alive_players, function (p)
      return table.every(room.alive_players, function (q)
        return p.hp >= q.hp
      end)
    end)
    if #to ~= 1 or to[1] == player or player.dead then return end
    to = to[1]
    if room:askToSkillInvoke(player, {
      skill_name = tianming.name,
      prompt = "#wzzz__tianming-ask::"..to.id,
    }) then
      room:doIndicate(player, { to })
      room:askToDiscard(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tianming.name,
        cancelable = false,
        prompt = "#tianming-invoke",
      })
      if not to.dead then
        to:drawCards(2, tianming.name)
      end
    end
  end,
})

return tianming
