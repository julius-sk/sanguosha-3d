local shimin = fk.CreateSkill {
  name = "shimin",
  dynamic_desc = function(self, player)
    local deleted = player:getTableMark("shimin_deleted-noclear")
    if #deleted > 0 then
      local str = {}
      for index, choice in ipairs({ "basic", "trick", "equip" }) do
        if table.contains(deleted, choice) then
          table.insert(str, "<s>" .. index .. "." .. Fk:translate(choice) .. "</s>")
        else
          table.insert(str, Fk:translate(choice))
        end
      end
      return "shimin_inner:" .. table.concat(str, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["shimin"] = "时悯",
  [":shimin"] = "准备阶段，你可以选择一项：1.基本牌；2.锦囊牌；3.装备牌；"..
  "4.<a href='#StormOption'>强攻</a>：获得一张因此移除类别的牌。然后令此类别的牌不受〖高世〗限制直到本回合结束。",

  [":shimin_inner"] = "准备阶段，你可以选择一项：{1}；"..
  "4.<a href='#StormOption'>强攻</a>：获得一张因此移除类别的牌。然后令此类别的牌不受“高世”限制直到本回合结束。",

  ["#shimin-invoke"] = "时悯：你可以选择一项，令此类别牌不受“高世”限制直到回合结束",
  ["#shimin-delete"] = "时悯：请删除一个选项",
  ["@shimin-turn"] = "时悯",

  ["$shimin1"] = "",
  ["$shimin2"] = "",
}

shimin:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shimin.name) and player.phase == Player.Start and
      #player:getTableMark("shimin_deleted-noclear") < 3
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = table.filter({ "basic", "trick", "equip", "StormOption" }, function(choice)
      return not table.contains(player:getTableMark("shimin_deleted-noclear"), choice)
    end)
    local choices = table.filter(all_choices, function(choice)
      if choice == "StormOption" and #all_choices < 3 then
        return false
      end
      return true
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = shimin.name,
      all_choices = all_choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local all_choices = table.filter({ "basic", "trick", "equip" }, function(c)
      return not table.contains(player:getTableMark("shimin_deleted-noclear"), c)
    end)

    if choice == "StormOption" then
      if #player:getTableMark("shimin_deleted-noclear") > 0 then
        local card = room:getCardsFromPileByRule(".|.|.|.|.|"..table.concat(player:getTableMark("shimin_deleted-noclear"), ","))
        if #card > 0 then
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, shimin.name, nil, false, player)
        end
      end
      local mark = player:getTableMark("@shimin-turn")
      table.insertTableIfNeed(mark, table.map(all_choices, function (c)
        return c.."_char"
      end))
      room:setPlayerMark(player, "@shimin-turn", mark)
    else
      room:addTableMarkIfNeed(player, "@shimin-turn", choice.."_char")
    end
    if choice == "StormOption" then
      choice = room:askToChoice(player, {
        choices = all_choices,
        skill_name = shimin.name,
        prompt = "#shimin-delete",
      })
      room:addTableMark(player, "shimin_deleted-noclear", choice)
    end
  end,
})

shimin:addLoseEffect(function(self, player, is_death)
  if not is_death then
    player.room:setPlayerMark(player, "shimin_deleted-noclear", 0)
  end
end)

return shimin
