
local jiejie = fk.CreateSkill{
  name = "ofl_shi__jiejie",
  attached_skill_name = "ofl_shi__jiejie&",
  related_skills = { "ofl_shi__qingshix" },
}

Fk:loadTranslationTable{
  ["ofl_shi__jiejie"] = "诫节",
  [":ofl_shi__jiejie"] = "每名角色的出牌阶段限一次，当前回合角色可以令你观看其手牌，然后你声明一种花色并选择一项："..
  "1.其本回合使用此花色的牌无次数限制；2.你弃置其该花色的一张牌。若其本轮没有对你造成过伤害，你可以对其发动〖清识〗。",

  ["#ofl_shi__jiejie"] = "诫节：观看你的手牌，然后声明一种花色并选择一项",
  ["#ofl_shi__jiejie-choice"] = "诫节：选择一种花色，令 %dest 本回合使用此花色牌无次数限制，或弃置其一张此花色牌",
  ["#ofl_shi__jiejie-choice2"] = "诫节：选择对 %dest 执行的一项",
  ["ofl_shi__jiejie_use"] = "其本回合使用%arg牌无次数限制",
  ["ofl_shi__jiejie_discard"] = "弃置其一张%arg牌",
  ["@ofl_shi__jiejie-turn"] = "诫节",
  ["#ofl_shi__jiejie-invoke"] = "诫节：是否对 %dest 发动“清识”？",

  ["$ofl_shi__jiejie1"] = "太傅但诛曹爽，安云不利国家？",
  ["$ofl_shi__jiejie2"] = "居其位，谋其政，可不忠乎？",
}

jiejie:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_shi__jiejie",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(jiejie.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local suit = room:askToViewCardsAndChoice(player, {
      cards = player:getCardIds("h"),
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      skill_name = jiejie.name,
      prompt = "#ofl_shi__jiejie-choice::"..player.id,
    })
    local choice = room:askToViewCardsAndChoice(player, {
      cards = player:getCardIds("h"),
      choices = { "ofl_shi__jiejie_use:::"..suit, "ofl_shi__jiejie_discard:::"..suit },
      skill_name = jiejie.name,
      prompt = "#ofl_shi__jiejie-choice2::"..player.id,
    })
    if choice:startsWith("ofl_shi__jiejie_use") then
      room:addTableMarkIfNeed(player, "@ofl_shi__jiejie-turn", suit)
    else
      local cards = table.filter(player:getCardIds("he"), function(id)
        return Fk:getCardById(id):getSuitString(true) == suit and not player:prohibitDiscard(id)
      end)
      if #cards > 0 then
        local card = room:askToChooseCard(player, {
          target = player,
          flag = { card_data = { { player:toLogString(), cards }  } },
          skill_name = jiejie.name,
        })
        room:throwCard(card, jiejie.name, player, player)
      end
    end
    if player.dead then return end
    if #room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == player and e.data.to == player
    end, Player.HistoryRound) == 0 and
      room:askToSkillInvoke(player, {
        skill_name = jiejie.name,
        prompt = "#ofl_shi__jiejie-invoke::"..player.id,
      }) then
      local skill = Fk.skills["ofl_shi__qingshix"] --[[@as TriggerSkill]]
      room:addSkill(skill)
      local event = fk.Damaged:new(room, player, {})
      event:setCostData(skill, { tos = { player } })
      skill:use(event, player, player, {})
    end
  end,
})

jiejie:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and
      table.contains(player:getTableMark("@ofl_shi__jiejie-turn"), data.card:getSuitString(true))
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

jiejie:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    local mark = player:getTableMark("@ofl_shi__jiejie-turn")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
})

return jiejie
