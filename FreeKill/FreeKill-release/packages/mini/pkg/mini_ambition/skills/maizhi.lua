local maizhi = fk.CreateSkill {
  name = "maizhi",
  tags = { Skill.GrowUp },
}

Fk:loadTranslationTable{
  ["maizhi"] = "迈志",
  [":maizhi"] = "<a href='GrowUpSkill'>成器（3）</a>，当你使用手牌中牌名字数最大的牌造成伤害后，你可以选择一项："..
  "1.本局游戏中受〖名典〗影响的牌不可被响应；2.选择一个牌名字数，令〖威著〗可以额外获得一张此字数的牌。"..
  "进学：四张牌名字数均不相同的牌进入弃牌堆。",

  ["@maizhi_growup"] = "迈志 进学",
  ["mingdian_update"] = "“名典”牌不可被响应",
  ["mini__weizhu_update"] = "“威著”可以额外获得一张牌",
  ["#maizhi-number"] = "迈志：选择一个牌名字数，令“威著”可以额外获得一张此字数的牌",

  ["$maizhi1"] = "",
  ["$maizhi2"] = "",
}

maizhi:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(maizhi.name) and
      data.card and
      player:usedSkillTimes(maizhi.name, Player.HistoryGame) < 3 and player:getMark("@maizhi_growup") == 0 and
      (player:hasSkill("mini__weizhu", true) or player:getMark("mingdian_update") == 0) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and use_event.data.card == data.card and
        use_event.data.extra_data and use_event.data.extra_data.maizhi
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local all_choices = { "mingdian_update", "mini__weizhu_update", "Cancel" }
    local choices = table.simpleClone(all_choices)
    if not player:hasSkill("mini__weizhu", true) then
      table.remove(choices, 2)
    end
    if player:getMark("mingdian_update") > 0 then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = maizhi.name,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "mingdian_update" then
      room:setPlayerMark(player, "mingdian_update", 1)
    else
      local nums = {}
      for _, name in ipairs(Fk:getAllCardNames("btde", true)) do
        table.insertIfNeed(nums, Fk:translate(name, "zh_CN"):len())
      end
      table.sort(nums)
      nums = table.map(nums, function (n)
        return tostring(n)
      end)
      choice = room:askToChoice(player, {
        choices = nums,
        skill_name = maizhi.name,
        prompt = "#maizhi-number",
      })
      choice = tonumber(choice)
      local mark = player:getTableMark("mini__weizhu")
      table.insert(mark, choice)
      table.sort(mark)
      room:setPlayerMark(player, "mini__weizhu", mark)
    end
    if player:usedSkillTimes(maizhi.name, Player.HistoryGame) < 3 then
      room:setPlayerMark(player, "@maizhi_growup", 4)
    end
  end,
})

maizhi:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(maizhi.name, true) and
      player:usedSkillTimes(maizhi.name, Player.HistoryGame) < 3 and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id):getNameLength() > data.card:getNameLength()
      end)
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.maizhi = true
  end,
})

maizhi:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    if player:getMark("@maizhi_growup") > 0 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if room:addTableMarkIfNeed(player, "maizhi_growup", info.beforeCard:getNameLength()) then
            room:removePlayerMark(player, "@maizhi_growup", 1)
            if player:getMark("@maizhi_growup") == 0 then
              room:setPlayerMark(player, "maizhi_growup", 0)
            end
          end
        end
      end
    end
  end,
})

maizhi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "maizhi_growup", 0)
  player.room:setPlayerMark(player, "@maizhi_growup", 0)
end)

return maizhi
