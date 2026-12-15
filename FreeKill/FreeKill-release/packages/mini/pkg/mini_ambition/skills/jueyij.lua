
local jueyij = fk.CreateSkill{
  name = "jueyij",
}

Fk:loadTranslationTable{
  ["jueyij"] = "绝弈",
  [":jueyij"] = "出牌阶段限一次，你可以失去1点体力并选择一项：1.摸三张牌；2.令手牌中随机X张伤害牌或回复牌在结算时结算两次"..
  "（X为拥有“入枰”标记的角色数）。然后你可以令一名拥有“入枰”标记的其他角色获得你的一张手牌，你下个回合此技能改为“出牌阶段限两次”。",

  ["#jueyij"] = "绝弈：失去1点体力并选择一项",
  ["jueyij_mark"] = "令手牌中%arg张伤害牌或回复牌额外结算一次",
  ["@@jueyij-inhand"] = "绝弈",
  ["#jueyij-choose"] = "绝弈：你可以令一名其他“入枰”角色获得你一张手牌，下回合此技能改为“出牌阶段限两次”",
  ["#jueyij-prey"] = "绝弈：获得 %src 一张手牌",

  ["$jueyij1"] = "",
  ["$jueyij2"] = "",
}

jueyij:addEffect("active", {
  anim_type = "masochism",
  prompt = "#jueyij",
  times = function (self, player)
    return player.phase == Player.Play and
      (1 + player:getMark("jueyij-turn") - player:usedSkillTimes(jueyij.name, Player.HistoryPhase)) or -1
  end,
  can_use = function (self, player)
    return player:usedSkillTimes(jueyij.name, Player.HistoryPhase) < 1 + player:getMark("jueyij-turn")
  end,
  card_num = 0,
  target_num = 0,
  interaction = function (self, player)
    local choices = { "draw3" }
    local n = #table.filter(Fk:currentRoom().alive_players, function (p)
      return p:getMark("@@ruping") > 0
    end)
    table.insert(choices, "jueyij_mark:::"..n)
    return UI.OptionBox { options = choices, direct_send = true }
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = #table.filter(room:getAlivePlayers(false), function (p)
      return p:getMark("@@ruping") > 0
    end)
    room:loseHp(player, 1, jueyij.name, player)
    if player.dead then return end
    if self.interaction.data == "draw3" then
      player:drawCards(3, jueyij.name)
    else
      local cards = table.filter(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).damage_type ~= nil or Fk:getCardById(id).is_recover_card
      end)
      cards = room:tableRandomPick(cards, n)
      for _, id in ipairs(cards) do
        room:setCardMark(Fk:getCardById(id), "@@jueyij-inhand", 1)
      end
    end
    if player:isKongcheng() then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getMark("@@ruping") > 0
    end)
    if #targets > 0 then
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#jueyij-choose",
        skill_name = jueyij.name,
        cancelable = true,
      })
      if #to > 0 then
        to = to[1]
        room:setPlayerMark(player, jueyij.name, 1)
        local card = room:askToChooseCard(to, {
          target = player,
          flag = "h",
          skill_name = jueyij.name,
          prompt = "#jueyij-prey:"..player.id,
        })
        room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonPrey, jueyij.name, nil, false, to)
      end
    end
  end
})

jueyij:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@jueyij-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalEffect = 1
  end,
})

jueyij:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(jueyij.name) > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, jueyij.name, 0)
    room:setPlayerMark(player, "jueyij-turn", 1)
  end,
})

return jueyij
