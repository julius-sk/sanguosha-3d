local kefu = fk.CreateSkill {
  name = "kefu",
  tags = { Skill.Compulsory },
  related_skills = { "wumu" },
}

Fk:loadTranslationTable{
  ["kefu"] = "克复",
  [":kefu"] = "锁定技，出牌阶段开始时，你展示并重铸任意张因〖班诏〗而无法使用的手牌，获得〖<a href=':wumu'>武穆</a>〗，" ..
  "且当你造成伤害后，你摸X张牌且使用【杀】的次数上限+1（X为你的“诏”数量）。",

  ["#kefu-choose"] = "克复：选择任意张因“班诏”无法使用的手牌用于展示并重铸",
}

kefu:addEffect(fk.EventPhaseStart, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:hasSkill(kefu.name)
  end,
  on_use = function (self, event, target, player, data)
    ---@type string
    local skillName = kefu.name
    local room = player.room

    if player:hasSkill("banzhao") and #player:getPile("banzhao_zhao") > 0 then
      local availableCards = table.filter(player:getCardIds("h"), function (id)
        return table.find(player:getPile("banzhao_zhao"), function (zhao)
          local zhaoNumber = Fk:getCardById(zhao).number
          return zhaoNumber > 0 and zhaoNumber == Fk:getCardById(id).number
        end) ~= nil
      end)
      local ids = room:askToCards(
        player,
        {
          min_num = 0,
          max_num = #availableCards,
          pattern = tostring(Exppattern{ id = availableCards }),
          skill_name = skillName,
          cancelable = false,
          prompt = "#kefu-choose",
        }
      )

      if #ids > 0 then
        player:showCards(ids)
        room:delay(2000)
        if not player:isAlive() then
          return false
        end

        room:recastCard(ids, player, skillName)
      end
    end

    if not player:isAlive() then
      return false
    end

    room:handleAddLoseSkills(player, kefu.related_skills[1])
    room:setPlayerMark(player, "kefu_buff", 1)
  end,
})

kefu:addEffect(fk.Damage, {
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:isAlive() and player:getMark("kefu_buff") > 0
  end,
  on_use = function (self, event, target, player, data)
    player:drawCards(#player:getPile("banzhao_zhao"), kefu.name)
    player.room:addPlayerMark(player, MarkEnum.SlashResidue)
  end,
})

return kefu
