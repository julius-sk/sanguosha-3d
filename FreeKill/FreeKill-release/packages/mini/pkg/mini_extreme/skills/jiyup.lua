local jiyup = fk.CreateSkill {
  name = "mini__jiyup",
}

Fk:loadTranslationTable{
  ["mini__jiyup"] = "戢羽",
  [":mini__jiyup"] = "每局游戏限零次，你可以将一张手牌当一张能造成属性伤害的牌使用。当你造成或受到伤害后，"..
  "你可以重铸你或当前回合角色的一张牌，若此牌花色与你本轮以此法重铸过的花色均不同，你摸一张牌且此技能可发动次数+1。",

  [":mini__jiyup_inner"] = "（还剩{1}次）你可以将一张手牌当一张能造成属性伤害的牌使用。当造成或受到伤害后，"..
  "你可以重铸你或当前回合角色的一张牌，若此牌花色与你本轮以此法重铸过的花色均不同，你摸一张牌且此技能可发动次数+1。",

  ["#mini__jiyup"] = "戢羽：将一张手牌当一张能造成属性伤害的牌使用",
  ["#mini__jiyup-choose"] = "戢羽：重铸你或当前回合角色一张牌，若为本轮未重铸过的花色，则摸一张牌且发动次数+1",
  ["#mini__jiyup-recast"] = "戢羽：重铸 %dest 一张牌，若为本轮未重铸过的花色，则摸一张牌且发动次数+1",
  ["@[suits]mini__jiyup-round"] = "戢羽",

  ["$mini__jiyup1"] = "",
  ["$mini__jiyup2"] = ""
}

jiyup:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "^peach",
  prompt = "#mini__jiyup",
  times = function(self, player)
    return player:getMark(jiyup.name) - player:usedEffectTimes(jiyup.name, Player.HistoryGame)
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  interaction = function(self, player)
    local all_names = Fk:currentRoom():getBanner(jiyup.name)
    local names = player:getViewAsCardNames(jiyup.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names}
  end,
  card_filter = function (self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getHandlyIds(), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = jiyup.name
    card:addSubcards(cards)
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedEffectTimes(jiyup.name, Player.HistoryGame) < player:getMark(jiyup.name)
  end,
  enabled_at_response = function (self, player, response)
    return not response and player:usedEffectTimes(jiyup.name, Player.HistoryGame) < player:getMark(jiyup.name)
  end,
  enabled_at_nullification = Util.FalseFunc,
})

local spec = {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiyup.name) and
      (not player:isNude() or not player.room.current:isNude())
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    if not player:isNude() then
      table.insert(targets, player)
    end
    if not room.current:isNude() then
      table.insertIfNeed(targets, room.current)
    end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = jiyup.name,
      prompt = "#mini__jiyup-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id
    if to == player then
      id = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = jiyup.name,
        cancelable = false,
        prompt = "#mini__jiyup-recast::"..to.id,
      })[1]
    else
      id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = jiyup.name,
        prompt = "#mini__jiyup-recast::"..to.id,
      })
    end
    local suit = Fk:getCardById(id).suit
    local yes = false
    if suit ~= Card.NoSuit and
      room:addTableMarkIfNeed(player, "@[suits]mini__jiyup-round", suit) then
      yes = true
    end
    room:recastCard({id}, to, jiyup.name)
    if yes and not player.dead then
      room:addPlayerMark(player, jiyup.name, 1)
      player:drawCards(1, jiyup.name)
    end
  end,
}

jiyup:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = spec.can_trigger,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

jiyup:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = spec.can_trigger,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

jiyup:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  if room:getBanner(jiyup.name) == nil then
    local all_names = Fk:getAllCardNames("btd")
    all_names = table.filter(all_names, function (name)
      return Fk:cloneCard(name).damage_type and Fk:cloneCard(name).damage_type ~= fk.NormalDamage
    end)
    room:setBanner(jiyup.name, all_names)
  end
end)

return jiyup
