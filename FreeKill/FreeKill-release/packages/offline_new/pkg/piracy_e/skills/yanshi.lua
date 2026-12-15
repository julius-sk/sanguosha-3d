local yanshi = fk.CreateSkill {
  name = "ofl__yanshi",
}

Fk:loadTranslationTable{
  ["ofl__yanshi"] = "魇噬",
  [":ofl__yanshi"] = "你的回合限X次，你可以视为使用一张无距离次数限制且本回合未使用过的伤害牌（X为你的“魔心”数-体力上限且至少为1）。",

  ["#ofl__yanshi"] = "魇噬：视为使用一张无距离次数限制的伤害牌",
}

yanshi:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#ofl__yanshi",
  times = function(self, player)
    return Fk:currentRoom():getCurrent() == player and
      math.max(player:getMark("@ofl__moxin") - player.maxHp, 1) - player:usedSkillTimes(yanshi.name, Player.HistoryTurn) or -1
  end,
  interaction = function (self, player)
    local all_names = Fk:getAllCardNames("bt")
    all_names = table.filter(all_names, function (name)
      return Fk:cloneCard(name).is_damage_card
    end)
    local names = player:getViewAsCardNames(yanshi.name, all_names, {}, player:getTableMark("ofl__yanshi-turn"),
      { bypass_distances = true, bypass_times = true })
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = yanshi.name
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function (self, player)
    return player:usedSkillTimes(yanshi.name, Player.HistoryTurn) < math.max(player:getMark("@ofl__moxin") - player.maxHp, 1)
  end,
  enabled_at_response = function (self, player, response)
    return not response and
      player:usedSkillTimes(yanshi.name, Player.HistoryTurn) < math.max(player:getMark("@ofl__moxin") - player.maxHp, 1)
  end,
})

yanshi:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(yanshi.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "ofl__yanshi-turn", data.card.trueName)
  end,
})

yanshi:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and table.contains(card.skillNames, yanshi.name)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, yanshi.name)
  end,
})

yanshi:addAcquireEffect(function (self, player, is_start)
  if not is_start and player.room.current == player then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == player then
        table.insertIfNeed(mark, use.card.trueName)
      end
    end, Player.HistoryTurn)
    room:setPlayerMark(player, "ofl__yanshi-turn", mark)
  end
end)

return yanshi
