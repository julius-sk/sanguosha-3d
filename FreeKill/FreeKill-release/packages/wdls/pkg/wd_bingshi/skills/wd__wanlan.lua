local wd__wanlan = fk.CreateSkill {
  name = "wd__wanlan"
}

Fk:loadTranslationTable{
  ['wd__wanlan'] = '挽澜',
  ['#wd__wanlan1-choose'] = '挽澜：你可以令一名体力值不大于你的角色摸一张牌',
  ['#wd__wanlan'] = '挽澜',
  ['#wd__wanlan2-choose'] = '挽澜：你可以弃置一名体力值大于你的角色的一张牌',
  [':wd__wanlan'] = '每回合各限一次，当你使用或打出红色牌时，你可以令一名体力值不大于你的角色摸一张牌；当你使用或打出黑色牌时，你可以弃置一名体力值大于你的角色的一张牌。',
}

wd__wanlan:addEffect(fk.AfterCardUseDeclared, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__wanlan) and data.card.color == Card.Red and
      player:usedSkillTimes(wd__wanlan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local to = player.room:askToChoosePlayers(player, {
      targets = table.map(table.filter(player.room:getAlivePlayers(), function(p)
        return player.hp >= p.hp 
      end), Util.IdMapper),
      min_num = 1,
      max_num = 1,
      prompt = "#wd__wanlan1-choose",
      skill_name = wd__wanlan.name
    })
    if #to > 0 then
      event:setCostData(skill, to[1])
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:getPlayerById(event:getCostData(skill)):drawCards(1, wd__wanlan.name)
  end,
})

wd__wanlan:addEffect(fk.CardResponding, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__wanlan) and data.card.color == Card.Red and
      player:usedSkillTimes(wd__wanlan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local to = player.room:askToChoosePlayers(player, {
      targets = table.map(table.filter(player.room:getAlivePlayers(), function(p)
        return player.hp >= p.hp 
      end), Util.IdMapper),
      min_num = 1,
      max_num = 1,
      prompt = "#wd__wanlan1-choose",
      skill_name = wd__wanlan.name
    })
    if #to > 0 then
      event:setCostData(skill, to[1])
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:getPlayerById(event:getCostData(skill)):drawCards(1, wd__wanlan.name)
  end,
})

wd__wanlan:addEffect(fk.AfterCardUseDeclared, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__wanlan) and data.card.color == Card.Black and
      player:usedSkillTimes(wd__wanlan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local targets = table.map(table.filter(player.room:getOtherPlayers(player), function(p)
      return (player.hp < p.hp and not p:isNude()) 
    end), Util.IdMapper)
    if #targets == 0 then return end
    local to = player.room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#wd__wanlan2-choose",
      skill_name = "wd__wanlan"
    })
    if #to > 0 then
      event:setCostData(skill, to[1])
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(event:getCostData(skill))
    local id = player.room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = "wd__wanlan"
    })
    player.room:throwCard({id}, "wd__wanlan", to, player)
  end,
})

wd__wanlan:addEffect(fk.CardResponding, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__wanlan) and data.card.color == Card.Black and
      player:usedSkillTimes(wd__wanlan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local targets = table.map(table.filter(player.room:getOtherPlayers(player), function(p)
      return (player.hp < p.hp and not p:isNude()) 
    end), Util.IdMapper)
    if #targets == 0 then return end
    local to = player.room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#wd__wanlan2-choose",
      skill_name = "wd__wanlan"
    })
    if #to > 0 then
      event:setCostData(skill, to[1])
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:getPlayerById(event:getCostData(skill))
    local id = player.room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = "wd__wanlan"
    })
    player.room:throwCard({id}, "wd__wanlan", to, player)
  end,
})

return wd__wanlan
