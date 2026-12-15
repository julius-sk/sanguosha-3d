
local tongwei = fk.CreateSkill {
  name = "mobile__tongwei",
}

Fk:loadTranslationTable {
  ["mobile__tongwei"] = "统围",
  [":mobile__tongwei"] = "出牌阶段限一次，你可以重铸手牌中任意张基本牌并选择一项：<br>"..
  "1.所有手牌中有同名牌的角色各弃置一张基本牌；<br>2.获得本回合因弃置进入弃牌堆的所有同名基本牌；<br>背水：移除一个可〖蹙国〗牌名。",

  ["#mobile__tongwei"] = "统围：重铸任意张基本牌，然后选择一项",
  ["#mobile__tongwei-choice"] = "统围：请选择一项",
  ["mobile__tongwei_discard"] = "有同名牌的角色各弃置一张基本牌",
  ["mobile__tongwei_prey"] = "获得本回合弃置的所有同名牌",
  ["mobile__tongwei_beishui"] = "移除一个可“蹙国”牌名",
  ["#mobile__tongwei-remove"] = "统围：请移除一个可“蹙国”牌名",

  ["$mobile__tongwei1"] = "",
  ["$mobile__tongwei2"] = "",
}

local U = require "packages.utility.utility"

tongwei:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#mobile__tongwei",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tongwei.name, Player.HistoryPhase) == 0
  end,
  card_filter = function (self, player, to_select, selected)
    return Fk:getCardById(to_select).type == Card.TypeBasic
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local names = {}
    for _, id in ipairs(effect.cards) do
      table.insertIfNeed(names, Fk:getCardById(id).trueName)
    end
    room:recastCard(effect.cards, player, tongwei.name)
    if player.dead then return end
    local choices = { "mobile__tongwei_discard", "mobile__tongwei_prey" }
    if #player:getTableMark("mobile__cuguo") > 0 then
      table.insert(choices, "mobile__tongwei_beishui")
    end
    local choice = room:askToChoice(player,{
      choices = choices,
      skill_name = tongwei.name,
      prompt = "#mobile__tongwei-choice",
      all_choices = {
        "mobile__tongwei_discard",
        "mobile__tongwei_prey",
        "mobile__tongwei_beishui",
      },
      cancelable = true,
    })
    if choice ~= "mobile__tongwei_prey" then
      for _, p in ipairs(room:getAlivePlayers()) do
        if table.find(p:getCardIds("h"), function (id)
          return table.contains(names, Fk:getCardById(id).trueName)
        end) then
          room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = false,
            skill_name = tongwei.name,
            cancelable = false,
            pattern = ".|.|.|.|.|basic",
          })
        end
      end
    end
    if choice ~= "mobile__tongwei_discard" and not player.dead then
      local cards = {}
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
        for _, move in ipairs(e.data) do
          if move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if table.contains(names, Fk:getCardById(info.cardId).trueName) and
                table.contains(room.discard_pile, info.cardId) then
                table.insertIfNeed(cards, info.cardId)
              end
            end
          end
        end
      end, Player.HistoryTurn)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tongwei.name, nil, false, player)
      end
    end
    if choice == "mobile__tongwei_beishui" and #player:getTableMark("mobile__cuguo") > 0 then
      choice = U.askForChooseCardNames(room, player, player:getTableMark("mobile__cuguo"), 1, 1, tongwei.name,
        "#mobile__tongwei-remove", nil, false)[1]
      room:removeTableMark(player, "mobile__cuguo", choice)
    end
  end,
})

return tongwei
