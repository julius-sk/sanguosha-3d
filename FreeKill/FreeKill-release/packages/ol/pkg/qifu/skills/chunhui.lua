local chunhui = fk.CreateSkill{
  name = "chunhui",
  tags = { Skill.Compulsory },
  dynamic_desc = function(self, player, lang)
    if player:getMark("chunhui") > 0 then
      return "chunhui_inner"
    end
  end,
}

Fk:loadTranslationTable{
  ["chunhui"] = "春晖",
  [":chunhui"] = "锁定技，准备阶段或当你受到伤害后，令一名角色交给你一张手牌。若此牌为黑色，本回合你或其下一次成为红色牌的目标时，"..
  "各弃置一张手牌。",

  [":chunhui_inner"] = "锁定技，准备阶段或当你受到伤害后，令一名角色交给你一张手牌。若此牌为黑色，本回合你或其下一次成为黑色牌的目标时，"..
  "各弃置一张手牌。",

  ["#chunhui-choose"] = "春晖：令一名角色交给你一张手牌，若为黑色则双方需弃置手牌",
  ["#chunhui-give"] = "春晖：请交给 %src 一张手牌，若为黑色则双方需弃置手牌",
  ["@@chunhui-turn"] = "春晖",
  ["@@chunhui_target-turn"] = "春晖",

  ["$chunhui1"] = "翩翩蝶儿舞流连，缓缓上云间。",
  ["$chunhui2"] = "渺渺涟骑一圈点，摇漾春如线。",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and not p:isKongcheng()
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = chunhui.name,
      prompt = "#chunhui-choose",
      cancelable = false,
    })[1]
    local cards = room:askToCards(to, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = chunhui.name,
      prompt = "#chunhui-give:"..player.id,
      cancelable = false,
    })
    local yes = Fk:getCardById(cards[1]).color == Card.Black
    room:obtainCard(player, cards, false, fk.ReasonGive, to, chunhui.name)
    if yes and room:getCurrent() then
      if not player.dead then
        room:addTableMarkIfNeed(player, "@@chunhui-turn", to)
      end
      if not to.dead then
        room:setPlayerMark(to, "@@chunhui_target-turn", 1)
      end
    end
  end,
}

chunhui:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chunhui.name) and player.phase == Player.Start and
      table.find(player.room.alive_players, function(p)
        return p ~= player and not p:isKongcheng()
      end)
  end,
  on_use = spec.on_use,
})

chunhui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chunhui.name) and
      table.find(player.room.alive_players, function(p)
        return p ~= player and not p:isKongcheng()
      end)
  end,
  on_use = spec.on_use,
})

chunhui:addEffect(fk.TargetConfirming, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player.dead or player ~= data.to or data.cancelled then return false end
    local color = data.card.color
    if player:getMark("@@chunhui-turn") ~= 0 and player:getMark(chunhui.name) + color == 2 then return true end
    for _, p in ipairs(player.room.alive_players) do
      if table.contains(p:getTableMark("@@chunhui-turn"), player) and p:getMark(chunhui.name) + color == 2 then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local color = data.card.color
    local tos = { player }
    if player:getMark(chunhui.name) + color == 2 then
      local mark = player:getTableMark("@@chunhui-turn")
      room:setPlayerMark(player, "@@chunhui-turn", 0)
      for _, p in ipairs(mark) do
        table.insertIfNeed(tos, p)
        if table.every(room.alive_players, function(p2)
          return not table.contains(p2:getTableMark("@@chunhui-turn"), p)
        end) then
          room:setPlayerMark(p, "@@chunhui_target-turn", 0)
        end
      end
    end
    for _, p in ipairs(room.alive_players) do
      if p ~= player and p:getMark(chunhui.name) + color == 2 and room:removeTableMark(p, "@@chunhui-turn", player) then
        table.insertIfNeed(tos, p)
      end
    end
    if table.every(room.alive_players, function(p)
      return not table.contains(p:getTableMark("@@chunhui-turn"), player)
    end) then
      room:setPlayerMark(player, "@@chunhui_target-turn", 0)
    end

    local result = room:askToJointCards(player, {
      min_num = 1,
      max_num = 1,
      players = tos,
      include_equip = false,
      will_throw = true,
      skill_name = chunhui.name,
      prompt = "#AskForDiscard:::1:1",
      cancelable = false
    })
    local moves = {}
    for p, v in pairs(result) do
      if v and #v > 0 then
        table.insert(moves, {
          ids = v,
          from = p,
          toArea = Card.DiscardPile,
          moveReason = fk.ReasonDiscard,
          proposer = p,
          skillName = chunhui.name,
        })
      end
    end
    if #moves > 0 then
      room:moveCards(table.unpack(moves))
    end
  end,
})

chunhui:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, chunhui.name, 0)
end)

return chunhui
