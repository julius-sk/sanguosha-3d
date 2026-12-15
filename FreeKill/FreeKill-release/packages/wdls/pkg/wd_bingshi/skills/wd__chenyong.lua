local wd__chenyong = fk.CreateSkill {
  name = "wd__chenyong"
}

Fk:loadTranslationTable{
  ['wd__chenyong'] = '沉勇',
  ['#wd__chenyong'] = '沉勇：声明你需使用或打出的牌名并指定目标，然后选择角色拼点',
  ['#wd__chenyong-choose'] = '沉勇：选择一名角色与其拼点，若你赢，视为你使用【%arg】',
  [':wd__chenyong'] = '当你需使用【杀】或【闪】时，你可以拼点，若你赢，视为你使用之。',
}

wd__chenyong:addEffect('viewas', {
  anim_type = "control",
  pattern = "slash,jink",
  prompt = "#wd__chenyong",
  interaction = function()
    local names = {"slash", "jink"}
    for _, name in ipairs(names) do
      local card = Fk:cloneCard(name)
      if ((Fk.currentResponsePattern == nil and card.skill:canUse(Self, card) and not Self:prohibitUse(card)) or
        (Fk.currentResponsePattern and Exppattern:Parse(Fk.currentResponsePattern):match(card))) then
        table.insertIfNeed(names, card.name)
      end
    end
    if #names == 0 then return false end
    return UI.ComboBox { choices = names }
  end,
  card_filter = function(self, player, to_select, selected)
    return false
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = wd__chenyong.name
    return card
  end,
  enabled_at_play = function(self, player)
    return not player:isKongcheng() and #table.filter(Fk:currentRoom().alive_players, function(p) return not p:isKongcheng() end) > 1
  end,
  enabled_at_response = function(self, player, response)
    return not response and not player:isKongcheng() and
      #table.filter(Fk:currentRoom().alive_players, function(p) return not p:isKongcheng() end) > 1
  end,
})

wd__chenyong:addEffect({fk.PreCardUse, fk.PreCardRespond}, {
  global = false,
  mute = true,
  priority = 10,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, "wd__chenyong")
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:doIndicate(player.id, TargetGroup:getRealTargets(data.tos))
    local targets = table.map(table.filter(room:getOtherPlayers(player), function(p) return not p:isKongcheng() end), Util.IdMapper)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#wd__chenyong-choose:::" .. data.card.name,
      skill_name = wd__chenyong.name
    })
    if #to > 0 then
      to = room:getPlayerById(to[1])
    else
      to = room:getPlayerById(table.random(targets))
    end
    local pindian = player:pindian({to}, "wd__chenyong")
    if pindian.results[to.id].winner == player then
      return false
    end
    return true
  end,
})

return wd__chenyong
