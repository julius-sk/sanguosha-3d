
local qingshix = fk.CreateSkill {
  name = "ofl_shi__qingshix",
}

Fk:loadTranslationTable{
  ["ofl_shi__qingshix"] = "清识",
  [":ofl_shi__qingshix"] = "每轮开始时或你受到伤害后，你可以选择一名角色并观看其身份牌，"..
  "然后若你与其阵营：相同，你与其各摸一张牌；不同，你弃置你与其各一张牌。",

  ["#ofl_shi__qingshix-choose"] = "清识：观看一名角色的身份牌，若与其阵营相同则各摸一张牌，否则你弃置双方各一张牌",

  ["$ofl_shi__qingshix1"] = "古之君子，入则致孝于亲，出则致节于国。",
  ["$ofl_shi__qingshix2"] = "君有报国之心，当思治国之事。",
  ["$ofl_shi__qingshix3"] = "他日吾为国忧，今日难至吾家矣。",
  ["$ofl_shi__qingshix4"] = "近于异志之人，必有诛连之祸。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      prompt = "#ofl_shi__qingshix-choose",
      skill_name = qingshix.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to, audio_index = player:isFriend(to[1]) and table.random { 1, 2 } or table.random { 3, 4 } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMarkIfNeed(player, qingshix.name, to)
    if player:isFriend(to) then
      player:drawCards(1, qingshix.name)
      if not to.dead then
        to:drawCards(1, qingshix.name)
      end
    else
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = qingshix.name,
        cancelable = false,
      })
      if not to:isNude() then
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = qingshix.name,
        })
        room:throwCard(id, qingshix.name, to, player)
      end
    end
  end,
}

qingshix:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qingshix.name)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

qingshix:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qingshix.name)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

qingshix:addEffect("visibility", {
  role_visible = function (self, player, target)
    if table.contains(player:getTableMark(qingshix.name), target) then
      return true
    end
  end,
})

return qingshix
