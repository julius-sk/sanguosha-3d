
local tuxi = fk.CreateSkill({
  name = "wzzz__tuxi",
})

Fk:loadTranslationTable {
  ["wzzz__tuxi"] = "突袭",
  [":wzzz__tuxi"] = "你的回合内限两次，当你不因此法获得牌后，你可以弃置至多X张手牌，" ..
  "然后获得至多等量名其他角色各一张手牌（X为获得的牌数且至多为2，若为本回合第二次发动则改为1）。",

  ["#wzzz__tuxi-choose"] = "突袭：你可以弃置至多%arg张手牌，获得至多等量其他角色各一张手牌",

  ["$wzzz__tuxi1"] = "袭贼无惧，来去自如！/",
  ["$wzzz__tuxi2"] = "突击，破敌之气！夜袭，丧敌之胆！",
}

tuxi:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  times = function(self, player)
    return 2 - player:usedSkillTimes(tuxi.name, Player.HistoryTurn)
  end,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuxi.name) and player:usedSkillTimes(tuxi.name, Player.HistoryTurn) < 2 and
        player.room:getCurrent() == player and not player:isKongcheng() and
        table.find(player.room:getOtherPlayers(player, false), function(p)
          return not p:isKongcheng()
        end) then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= tuxi.name then
          return true
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    if player:usedSkillTimes(tuxi.name, Player.HistoryTurn) > 0 then
      n = 1
    else
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand and move.skillName ~= tuxi.name then
          n = n + #move.moveInfo
          if n > 1 then
            n = 2
            break
          end
        end
      end
    end
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = n,
      min_card_num = 1,
      max_card_num = n,
      targets = targets,
      skill_name = tuxi.name,
      will_throw = true,
      equal = true,
      prompt = "#wzzz__tuxi-choose:::" .. n,
    })
    if #tos > 0 and #cards > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { cards = cards, tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local costData = event:getCostData(self)
    local tos = costData.tos or {}
    room:throwCard(costData.cards, tuxi.name, player, player)
    for _, to in ipairs(tos) do
      if player.dead then return end
      if not to:isKongcheng() then
        local cid = room:askToChooseCard(player, {
          target = to,
          flag = "h",
          skill_name = tuxi.name,
        })
        room:obtainCard(player, cid, false, fk.ReasonPrey, player, tuxi.name)
      end
    end
  end,
})

return tuxi
