
local jiaojie = fk.CreateSkill {
  name = "jiaojie",
  tags = { Skill.AttachedKingdom },
  attached_kingdom = { "wei" },
}

Fk:loadTranslationTable{
  ["jiaojie"] = "矫节",
  [":jiaojie"] = "魏势力技，当你使用牌后，你可以获得其他目标角色各一张牌。若获得牌中有与本回合被使用的首张牌类型不同的牌，"..
  "你失去等同于这些牌数量的体力或变更势力至吴。",

  ["@jiaojie_record-turn"] = "矫节",
  ["#jiaojie-invoke"] = "矫节：你可以获得其他目标角色各一张牌",
  ["jiaojie_loseHp"] = "失去%arg点体力",
  ["jiaojie_kingdom"] = "变更势力至吴",

  ["$jiaojie1"] = "",
  ["$jiaojie2"] = "",
}

jiaojie:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiaojie.name) and
      table.find(data.tos, function (p)
        return p ~= player and not p:isNude()
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = jiaojie.name,
      prompt = "#jiaojie-invoke",
    }) then
      local tos = data.tos
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local firstType = player:getMark("@jiaojie_record-turn")

    local diffNum = 0
    for _, to in ipairs(data.tos) do
      if player.dead then return end
      if to ~= player and not to:isNude() then
        local id = room:askToChooseCard(player, {
          target = to,
          flag = "he",
          skill_name = jiaojie.name,
        })

        if Fk:getCardById(id):getTypeString() ~= firstType then
          diffNum = diffNum + 1
        end

        room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, jiaojie.name, nil, false, player)
        if player.dead then return end
      end
    end

    if diffNum > 0 then
      local choice = room:askToChoice(player, {
        choices = { "jiaojie_loseHp:::" .. diffNum, "jiaojie_kingdom" },
        skill_name = jiaojie.name,
      })
      if choice == "jiaojie_kingdom" then
        room:changeKingdom(player, "wu", true)
      else
        room:loseHp(player, diffNum, jiaojie.name)
      end
    end
  end,
})

jiaojie:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return
      player:getMark("@jiaojie_record-turn") == 0 and
      player:hasSkill(jiaojie.name, true) and
      player.room.logic:getCurrentEvent():findParent(GameEvent.Turn)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@jiaojie_record-turn", data.card:getTypeString())
  end,
})

jiaojie:addAcquireEffect(function (self, player)
  local room = player.room
  if room.logic:getCurrentEvent():findParent(GameEvent.Turn) then
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      room:setPlayerMark(player, "@jiaojie_record-turn", e.data.card:getTypeString())
      return true
    end, Player.HistoryTurn)
  end
end)

return jiaojie
