
local yanhui = fk.CreateSkill {
  name = "ofl_shi__yanhui",
}

Fk:loadTranslationTable{
  ["ofl_shi__yanhui"] = "焰洄",
  [":ofl_shi__yanhui"] = "你使用牌指定目标时，可以弃置一名目标角色的一张牌，其本回合不能使用此颜色的牌，且" ..
  "此阶段结束时，你选择一项：1.对一名本回合弃置过牌的角色造成1点火焰伤害；2.摸X张牌（X为本回合失去过手牌的角色数）。",

  ["#ofl_shi__yanhui-invoke"] = "焰洄：你可以弃置一名目标角色的一张牌",
  ["#ofl_shi__yanhui-choose"] = "焰洄：你可以对一名角色造成1点火焰伤害，或点“取消”摸%arg张牌",
  ["#ofl_shi__yanhui-force"] = "焰洄：对一名角色造成1点火焰伤害",
  ["@ofl_shi__yanhui-turn"] = "焰洄禁用",

  ["$ofl_shi__yanhui1"] = "既有夺城之力，所图岂在一方！",
  ["$ofl_shi__yanhui2"] = "你我同心共志，天下垂手可得！",
  ["$ofl_shi__yanhui3"] = "便趁此胜，作气连捷！",
  ["$ofl_shi__yanhui4"] = "敌势已弱，进起胜焰！",
  ["$ofl_shi__yanhui5"] = "引子敬而定宏图，振长策共吞天下！",
  ["$ofl_shi__yanhui6"] = "闻弦歌而知雅意，抚瑶琴以会群英！",
}

yanhui:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(yanhui.name) and
      data.firstTarget and
      table.find(data.use.tos, function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data.use.tos, function (p)
      return not p:isNude()
    end)
    if not table.find(player:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end) then
      room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = yanhui.name,
        pattern = "false",
        prompt = "#ofl_shi__yanhui-invoke",
        cancelable = true,
      })
      return
    end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = yanhui.name,
      prompt = "#ofl_shi__yanhui-invoke",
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
    if room.logic:getCurrentEvent():findParent(GameEvent.Phase) then
      room:setPlayerMark(player, "ofl_shi__yanhui_used-phase", 1)
    end
    if to == player then
      local ids = room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = yanhui.name,
        cancelable = false,
      })

      if #ids > 0 then
        local color = Fk:getCardById(ids[1]):getColorString()
        if color ~= "nocolor" then
          room:addTableMarkIfNeed(to, "@ofl_shi__yanhui-turn", color)
        end
      end
    else
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = yanhui.name,
      })
      local color = Fk:getCardById(id):getColorString()
      if color ~= "nocolor" then
        room:addTableMarkIfNeed(to, "@ofl_shi__yanhui-turn", color)
      end
      room:throwCard(id, yanhui.name, to, player)
    end
  end
})

yanhui:addEffect(fk.EventPhaseEnd, {
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("ofl_shi__yanhui_used-phase") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets1, targets2 = {}, {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.from then
          if move.moveReason == fk.ReasonDiscard and not move.from.dead then
            table.insertIfNeed(targets1, move.from)
          end
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              table.insertIfNeed(targets2, move.from)
              break
            end
          end
        end
      end
    end, Player.HistoryTurn)
    if #targets1 > 0 then
      local cancelable = player:getMark("@@ofl_shi__xiongzi") == 0
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets1,
        skill_name = yanhui.name,
        prompt = cancelable and "#ofl_shi__yanhui-choose:::"..#targets2 or "#ofl_shi__yanhui-force",
        cancelable = cancelable,
      })
      if #to > 0 then
        room:damage{
          from = player,
          to = to[1],
          damage = 1,
          damageType = fk.FireDamage,
          skillName = yanhui.name,
        }
      else
        player:drawCards(#targets2, yanhui.name)
      end
    elseif #targets2 > 0 then
      player:drawCards(#targets2, yanhui.name)
      return
    end
  end,
})

yanhui:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and
      table.find(player:getTableMark("@ofl_shi__yanhui-turn"), function(color)
        return card:matchPattern(".|.|"..color)
      end)
  end,
})

return yanhui
