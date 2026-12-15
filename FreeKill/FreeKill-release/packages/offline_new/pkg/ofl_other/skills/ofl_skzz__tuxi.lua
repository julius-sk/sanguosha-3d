
local tuxi = fk.CreateSkill{
  name = "ofl_skzz__tuxi",
}

Fk:loadTranslationTable{
  ["ofl_skzz__tuxi"] = "突袭",
  [":ofl_skzz__tuxi"] = "摸牌阶段，你可以少摸任意张牌，获得等量其他角色的各一张手牌并展示，若你获得的牌均为【闪】，则对相同角色重复此流程。",

  ["#ofl_skzz__tuxi-choose"] = "突袭：你可以少摸至多%arg张牌，获得等量其他角色各一张手牌，若均为【闪】则重复获得",

  ["$ofl_skzz__tuxi1"] = "没有防备我吧。",
  ["$ofl_skzz__tuxi2"] = "逍遥津下会吴侯！",
}

tuxi:addEffect(fk.DrawNCards, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tuxi.name) and data.n > 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = data.n,
      prompt = "#ofl_skzz__tuxi-choose:::"..data.n,
      skill_name = tuxi.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    data.n = data.n - #tos
    local yes, looplock = true, 0
    while yes and looplock < 20 do
      for _, to in ipairs(tos) do
        if player.dead then return end
        if not (to.dead or to:isKongcheng()) then
          looplock = 0
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "h",
            skill_name = tuxi.name,
          })
          yes = Fk:getCardById(id).trueName == "jink"
          room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, tuxi.name, nil, true, player)
          if table.contains(player:getCardIds("h"), id) then
            player:showCards(id)
          end
        else
          looplock = looplock + 1
          if looplock > 20 then
            return
          end
        end
      end
    end
  end,
})

return tuxi
