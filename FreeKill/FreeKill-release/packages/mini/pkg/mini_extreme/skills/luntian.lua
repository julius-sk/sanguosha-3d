
local luntian = fk.CreateSkill {
  name = "mini__luntian",
}

Fk:loadTranslationTable{
  ["mini__luntian"] = "论天",
  [":mini__luntian"] = "摸牌阶段结束时，你可以与至多四名角色各弃置一张牌，然后你进行一次判定：弃置牌颜色与判定牌相同的角色，"..
  "获得该颜色的“天”标记直到你的下个回合开始。<br>"..
  "拥有“天”标记的角色只能使用与标记颜色相同的【杀】或虚拟【杀】，且使用与标记颜色相同的【杀】不可被响应。",

  ["#mini__luntian-invoke"] = "论天：是否发动“论天”，与至多四名角色各弃置一张牌？",
  ["#mini__luntian-choose"] = "论天：与至多四名角色各弃置一张牌，然后进行判定并获得“天”标记",
  ["@mini__luntian"] = "天",

  ["$mini__luntian1"] = "",
  ["$mini__luntian2"] = "",
}

luntian:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luntian.name) and player.phase == Player.Draw and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if not table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = luntian.name,
        pattern = "false",
        prompt = "#mini__luntian-invoke",
        cancelable = true,
      })
      return
    end
    return room:askToSkillInvoke(player, {
      skill_name = luntian.name,
      prompt = "#mini__luntian-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 4,
      skill_name = luntian.name,
      cancelable = true,
      prompt = "#mini__luntian-choose",
    })
    table.insert(tos, player)
    room:sortByAction(tos)
    local result = {}
    for _, p in ipairs(tos) do
      if not p:isNude() then
        local card = room:askToDiscard(p, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = luntian.name,
          cancelable = false,
          skip = true,
        })
        if #card > 0 then
          local color = Fk:getCardById(card[1]):getColorString()
          if color ~= "nocolor" then
            result[p] = color
          end
          room:throwCard(card, luntian.name, p, p)
        end
      end
    end
    if player.dead then return end
    local judge = {
      who = player,
      reason = luntian.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    if judge.card and not player.dead then
      for p, v in pairs(result) do
        if not p.dead and v == judge.card:getColorString() then
          room:setPlayerMark(p, "@mini__luntian", v)
          room:setPlayerMark(p, luntian.name, player)
        end
      end
    end
  end,
})

luntian:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark(luntian.name) == player then
        room:setPlayerMark(p, "@mini__luntian", 0)
        room:setPlayerMark(p, luntian.name, 0)
      end
    end
  end,
})

luntian:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      data.card:getColorString() == player:getMark("@mini__luntian")
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive()
  end,
})

luntian:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@mini__luntian") ~= 0 and card and card.trueName == "slash" then
      return #Card:getIdList(card) > 0 and card:getColorString() ~= player:getMark("@mini__luntian")
    end
  end,
})

luntian:addLoseEffect(function (self, player, is_death)
  if is_death then
    local room = player.room
    for _, p in ipairs(room.alive_players) do
      if p:getMark(luntian.name) == player then
        room:setPlayerMark(p, "@mini__luntian", 0)
        room:setPlayerMark(p, luntian.name, 0)
      end
    end
  end
end)

return luntian
