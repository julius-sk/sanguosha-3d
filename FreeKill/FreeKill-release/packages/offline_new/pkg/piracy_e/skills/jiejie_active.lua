
local jiejie_active = fk.CreateSkill {
  name = "ofl_shi__jiejie&",
  max_branches_use_time = function(self, player)
    local ret = {}
    for _, to in ipairs(Fk:currentRoom().players) do
      if to ~= player then
        ret[tostring(to.id)] = {
          [Player.HistoryPhase] = 1,
        }
      end
    end
    return ret
  end,
}

Fk:loadTranslationTable{
  ["ofl_shi__jiejie&"] = "诫节",
  [":ofl_shi__jiejie&"] = "出牌阶段限一次，你可以令辛宪英观看其手牌，然后其声明一种花色并选择一项："..
  "1.你本回合使用此花色的牌无次数限制；2.其弃置你该花色的一张牌。若你本轮没有对其造成过伤害，其可以对你发动〖清识〗。",

  ["#ofl_shi__jiejie&"] = "诫节：令辛宪英观看你的手牌，然后其声明一种花色并选择一项",
}

jiejie_active:addEffect("active", {
  mute = true,
  prompt = "#ofl_shi__jiejie&",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p ~= player and p:hasSkill("ofl_shi__jiejie") and
          jiejie_active:withinBranchTimesLimit(player, tostring(p.id), Player.HistoryPhase)
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select:hasSkill("ofl_shi__jiejie") and
      jiejie_active:withinBranchTimesLimit(player, tostring(to_select.id), Player.HistoryPhase)
  end,
  history_branch = function(self, player, data)
    return tostring(data.tos[1].id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "ofl_shi__jiejie", "support")
    target:broadcastSkillInvoke("ofl_shi__jiejie")
    target:addSkillUseHistory("ofl_shi__jiejie", 1)
    local suit = room:askToViewCardsAndChoice(target, {
      cards = player:getCardIds("h"),
      choices = { "log_spade", "log_heart", "log_club", "log_diamond" },
      skill_name = "ofl_shi__jiejie",
      prompt = "#ofl_shi__jiejie-choice::"..player.id,
    })
    local choice = room:askToViewCardsAndChoice(target, {
      cards = player:getCardIds("h"),
      choices = { "ofl_shi__jiejie_use:::"..suit, "ofl_shi__jiejie_discard:::"..suit },
      skill_name = "ofl_shi__jiejie",
      prompt = "#ofl_shi__jiejie-choice2::"..player.id,
    })
    if choice:startsWith("ofl_shi__jiejie_use") then
      room:addTableMarkIfNeed(player, "@ofl_shi__jiejie-turn", suit)
    else
      local cards = table.filter(player:getCardIds("he"), function(id)
        return Fk:getCardById(id):getSuitString(true) == suit and not target:prohibitDiscard(id)
      end)
      if #cards > 0 then
        local card = room:askToChooseCard(target, {
          target = player,
          flag = { card_data = { { player:toLogString(), cards }  } },
          skill_name = "ofl_shi__jiejie",
        })
        room:throwCard(card, "ofl_shi__jiejie", player, target)
      end
    end
    if player.dead or target.dead then return end
    if #room.logic:getActualDamageEvents(1, function (e)
      return e.data.from == player and e.data.to == target
    end, Player.HistoryRound) == 0 and
      room:askToSkillInvoke(target, {
        skill_name = "ofl_shi__jiejie",
        prompt = "#ofl_shi__jiejie-invoke::"..player.id,
      }) then
      local skill = Fk.skills["ofl_shi__qingshix"] --[[@as TriggerSkill]]
      room:addSkill(skill)
      local event = fk.Damaged:new(room, target, {})
      event:setCostData(skill, { tos = { player } })
      skill:use(event, player, target, {})
    end
  end,
})

return jiejie_active
