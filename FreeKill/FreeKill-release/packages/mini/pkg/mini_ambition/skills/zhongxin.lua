local zhongxin = fk.CreateSkill {
  name = "zhongxin",
  dynamic_desc = function(self, player)
    local zhongxinDeleted = player:getTableMark("zhongxin_deleted-noclear")
    if #zhongxinDeleted > 0 then
      local str = {}
      for index, choice in ipairs({ "zhongxin_give", "zhongxin_prey", "zhongxin_damage" }) do
        if table.contains(zhongxinDeleted, choice) then
          table.insert(str, "<s>" .. index .. "." .. Fk:translate(choice) .. "</s>")
        else
          table.insert(str, index .. "." .. Fk:translate(choice))
        end
      end
      return "zhongxin_inner:" .. table.concat(str, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["zhongxin"] = "众信",
  [":zhongxin"] = "每种牌名限一次，当你使用非装备牌结算结束后，若你有可选择的选项，你可以令一名其他角色获得此牌，" ..
  "然后你选择本回合未选择过的一项：1.令其交给你一张不同牌名的牌；2.获得其手牌中所有此技能记录牌名的牌；3.令其本回合受到的伤害+1（不可叠加）；" ..
  "4.<a href='#StormOption'>强攻</a>：记录一种基本牌牌名。",

  [":zhongxin_inner"] = "每种牌名限一次，当你使用非装备牌结算结束后，若你有可选择的选项，你可以令一名其他角色获得此牌，" ..
  "然后你选择本回合未选择过的一项：{1}；4.<a href='#StormOption'>强攻</a>：记录一种基本牌牌名。",

  ["@$zhongxin_used-noclear"] = "众信已使用",
  ["#zhongxin-invoke"] = "众信：你可将 %arg 交给一名其他角色，然后选择一项效果",
  ["zhongxin_give"] = "令其交给你一张不同牌名的牌",
  ["zhongxin_prey"] = "获得其手牌中所有此技能记录牌名的牌",
  ["zhongxin_damage"] = "令其本回合受到的伤害+1（不可叠加）",
  ["@$zhongxin_record-noclear"] = "众信记录",
  ["#zhongxin-give"] = "众信：请交给 %src 一张牌名不为【%arg】的牌",
  ["#zhongxin-add"] = "众信：请选择并记录一种牌名",
  ["@zhongxin_damage-turn"] = "众信 伤害+",
  ["#zhongxin-delete"] = "众信：请选择并删除一个选项",

  ["$zhongxin1"] = "苍生之愿，即贫道所愿也。",
  ["$zhongxin2"] = "汝可诬我为贼，然逆万民之意者，亦当为贼。",
}

local zhongxinChoices = { "zhongxin_give", "zhongxin_prey", "zhongxin_damage", "StormOption" }

zhongxin:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.card.type ~= Card.TypeEquip and
      player.room:getCardArea(data.card) == Card.Processing and
      player:hasSkill(zhongxin.name) and
      not table.contains(player:getTableMark("@$zhongxin_used-noclear"), data.card.trueName) and
      table.find(zhongxinChoices, function(choice)
        if choice == "StormOption" and #player:getTableMark("zhongxin_deleted-noclear") >= #zhongxinChoices - 2 then
          return false
        end

        return
          not table.contains(player:getTableMark("zhongxin_chosen-turn"), choice) and
          not table.contains(player:getTableMark("zhongxin_deleted-noclear"), choice)
      end) and
      table.find(player.room.alive_players, function(p) return p ~= player end)
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = player.room:getOtherPlayers(player, false),
        skill_name = zhongxin.name,
        prompt = "#zhongxin-invoke:::" .. data.card:toLogString(),
      }
    )

    if #tos > 0 then
      player.room:addTableMarkIfNeed(player, "@$zhongxin_used-noclear", data.card.trueName)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = zhongxin.name
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:obtainCard(to, data.card, true, fk.ReasonPrey, to, skillName)

    local allChoices = table.filter(zhongxinChoices, function(choice)
      return not table.contains(player:getTableMark("zhongxin_deleted-noclear"), choice)
    end)

    local choices = table.filter(allChoices, function(choice)
      if choice == "StormOption" and #allChoices < 3 then
        return false
      end

      return not table.contains(player:getTableMark("zhongxin_chosen-turn"), choice)
    end)

    local choice = player.room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = zhongxin.name,
        all_choices = allChoices,
      }
    )

    room:addTableMark(player, "zhongxin_chosen-turn", choice)

    local resultList = {}
    if choice == zhongxinChoices[4] then
      table.insertTable(resultList, choices)
    else
      resultList = { choice }
    end

    if table.contains(resultList, zhongxinChoices[4]) then
      local basics = table.filter(Fk:getAllCardNames("b", true), function(name)
        return not table.contains(player:getTableMark("@$zhongxin_record-noclear"), name)
      end)

      local basic = player.room:askToChoice(
        player,
        {
          choices = basics,
          skill_name = skillName,
          prompt = "#zhongxin-add",
        }
      )

      room:addTableMark(player, "@$zhongxin_record-noclear", basic)
    end
    if table.contains(resultList, zhongxinChoices[1]) then
      local ids = room:askToCards(
        to,
        {
          min_num = 1,
          max_num = 1,
          pattern = "^" .. data.card.trueName,
          skill_name = skillName,
          prompt = "#zhongxin-give:" .. player.id .. "::" .. data.card.trueName,
          cancelable = false,
          include_equip = true,
        }
      )

      if #ids > 0 then
        room:obtainCard(player, ids, true, fk.ReasonGive, to, skillName)
      end
    end
    if table.contains(resultList, zhongxinChoices[2]) then
      local zhongxinRecord = player:getTableMark("@$zhongxin_record-noclear")
      if #zhongxinRecord > 0 then
        local toObtain = table.filter(to:getCardIds("h"), function(id)
          return table.contains(zhongxinRecord, Fk:getCardById(id).trueName)
        end)

        if #toObtain > 0 then
          room:obtainCard(player, toObtain, true, fk.ReasonPrey, player, skillName)
        end
      end
    end
    if table.contains(resultList, zhongxinChoices[3]) then
      room:setPlayerMark(to, "@zhongxin_damage-turn", 1)
    end

    if table.contains(resultList, zhongxinChoices[4]) then
      table.removeOne(allChoices, "StormOption")
      local toRemove = player.room:askToChoice(
        player,
        {
          choices = allChoices,
          skill_name = zhongxin.name,
          prompt = "#zhongxin-delete",
        }
      )

      room:addTableMark(player, "zhongxin_deleted-noclear", toRemove)
    end
  end,
})

zhongxin:addEffect(fk.DamageInflicted, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:isAlive() and player:getMark("@zhongxin_damage-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@zhongxin_damage-turn"))
  end,
})

zhongxin:addLoseEffect(function(self, player, isDeath)
  if not isDeath then
    local room = player.room
    room:setPlayerMark(player, "@$zhongxin_used-noclear", 0)
    room:setPlayerMark(player, "@$zhongxin_record-noclear", 0)
    room:setPlayerMark(player, "zhongxin_deleted-noclear", 0)
  end
end)

return zhongxin
