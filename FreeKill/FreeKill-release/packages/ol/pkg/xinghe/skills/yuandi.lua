local yuandi = fk.CreateSkill {
  name = "ol__yuandi",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if #player:getTableMark(self.name) == 0 then
      return "dummyskill"
    else
      local str = {}
      for _, name in ipairs(player:getTableMark(self.name)) do
        if table.find(player:getTableMark("ol__yuandi_record-turn"), function (dat)
          return dat[1] == name
        end) then
          table.insert(str, "<font color='grey'>【"..Fk:translate(name).."】</font>")
        else
          table.insert(str, "【"..Fk:translate(name).."】")
        end
      end
      return "ol__yuandi_inner:"..table.concat(str, "")
    end
  end,
}

Fk:loadTranslationTable{
  ["ol__yuandi"] = "元嫡",
  [":ol__yuandi"] = "锁定技，当每回合首次有【杀】【闪】【桃】为一组的牌名均进入过弃牌堆后，你摸一张牌。"..
  "若其中有牌不因使用进入弃牌堆，且剩余牌名数大于一，你移除一个牌名。",

  [":ol__yuandi_inner"] = "锁定技，当每回合首次有{1}为一组的牌名均进入过弃牌堆后，你摸一张牌。"..
  "若其中有牌不因使用进入弃牌堆，且剩余牌名数大于一，你移除一个牌名。",

  ["#ol__yuandi-remove"] = "元嫡：请移除一个牌名",

  ["$ol__yuandi1"] = "犹记少年初遇，君予我一往情深。",
  ["$ol__yuandi2"] = "年少缘起，此情无人可代。",
}

yuandi:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yuandi.name) then
      local all_names = player:getTableMark(yuandi.name)
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(all_names, Fk:getCardById(info.cardId).trueName) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local names = player:getTableMark("ol__yuandi_record")
    if #names == 0 then
      names = player:getTableMark(yuandi.name)
    end
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          table.removeOne(names, Fk:getCardById(info.cardId).trueName)
        end
      end
    end
    if #names > 0 then
      event:setCostData(self, { mute = true })
    end
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names, all_names = player:getTableMark("ol__yuandi_record"), player:getTableMark(yuandi.name)
    if #names == 0 then
      names = all_names
    end
    local removeChoice = (player:getMark("ol__yuandi_remove") > 0)
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          local name = Fk:getCardById(info.cardId).trueName
          if table.contains(all_names, name) then
            table.removeOne(names, name)
            if move.moveReason ~= fk.ReasonUse then
              removeChoice = true
            end
          end
        end
      end
    end
    room:setPlayerMark(player, "ol__yuandi_record", names)
    if removeChoice then
      room:setPlayerMark(player, "ol__yuandi_remove", 1)
    end
    if #names > 0 then return end
    if player:getMark("ol__yuandi_draw-turn") == 0 then
      room:setPlayerMark(player, "ol__yuandi_draw-turn", 1)
      player:drawCards(1, yuandi.name)
      if player.dead then return end
    end
    if removeChoice then
      room:setPlayerMark(player, "ol__yuandi_remove", 0)
      all_names = player:getTableMark(yuandi.name)
      if #all_names > 1 then
        local choice = room:askToChoice(player, {
          skill_name = yuandi.name,
          prompt = "#ol__yuandi-remove",
          choices = all_names,
          cancelable = false,
        })
        room:removeTableMark(player, yuandi.name, choice)
      end
    end
  end,
})

yuandi:addAcquireEffect(function (self, player, is_start, src)
  player.room:setPlayerMark(player, yuandi.name, { "slash", "jink", "peach" })
end)

yuandi:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, yuandi.name, 0)
  room:setPlayerMark(player, "ol__yuandi_record", 0)
  room:setPlayerMark(player, "ol__yuandi_remove", 0)
  room:setPlayerMark(player, "ol__yuandi_draw-turn", 0)
end)

return yuandi
