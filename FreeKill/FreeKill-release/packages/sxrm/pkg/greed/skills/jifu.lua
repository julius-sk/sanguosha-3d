
local jifu = fk.CreateSkill {
  name = "jifu",
  add_skills = { "#occupy_equip_skill" },
}

Fk:loadTranslationTable{
  ["jifu"] = "羁缚",
  [":jifu"] = "每轮开始时，你可以获得一名其他角色所有手牌并<a href='occupy_equip'>占有</a>其装备区直到本轮结束；"..
  "期间其使用牌无距离次数限制，每次摸牌时改为获得你等量张牌，若你的牌不足，改为对你造成等量伤害。",

  ["#jifu-choose"] = "羁缚：获得一名其他角色所有手牌且本轮占有其装备区！",
  ["#jifu-prey"] = "羁缚：获得 %src %arg张牌",
}

jifu:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jifu.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#jifu-choose",
      skill_name = jifu.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "jifu-round", to)
    room:setPlayerMark(to, "@[chara]occupy_equip", player.id)
    if not to:isKongcheng() then
      room:moveCardTo(to:getCardIds("h"), Card.PlayerHand, player, fk.ReasonPrey, jifu.name, nil, false, player)
    end
  end,
})

jifu:addEffect(fk.RoundEnd, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("jifu-round") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local to = player:getMark("jifu-round")
    if to:getMark("@[chara]occupy_equip") == player.id then
      room:setPlayerMark(to, "@[chara]occupy_equip", 0)
    end
  end,
})

jifu:addEffect(fk.BeforeDrawCard, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jifu.name) and
      target == player:getMark("jifu-round") and data.num > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.num
    data.num = 0
    if n > #player:getCardIds("he") then
      room:damage{
        from = target,
        to = player,
        damage = n,
        skillName = jifu.name,
      }
    else
      local cards = room:askToChooseCards(target, {
        target = player,
        min = n,
        max = n,
        flag = "he",
        skill_name = jifu.name,
        prompt = "#jifu-prey:"..player.id.."::"..n,
      })
      room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonPrey, jifu.name, nil, false, target)
    end
  end,
})

jifu:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(jifu.name) and player == p:getMark("jifu-round")
      end)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(jifu.name) and player == p:getMark("jifu-round")
      end)
  end,
})

return jifu
