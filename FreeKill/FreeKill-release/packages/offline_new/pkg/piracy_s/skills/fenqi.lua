local fenqi = fk.CreateSkill {
  name = "ofl__fenqi",
}

Fk:loadTranslationTable{
  ["ofl__fenqi"] = "焚骑",
  [":ofl__fenqi"] = "出牌阶段限一次，你可以移去一个标记，获得一张<a href=':at_one_fling'>【一鼓作气】</a>。",

  ["#ofl__fenqi"] = "焚骑：移去一个标记，获得一张【一鼓作气】",
}

fenqi:addEffect("active", {
  anim_type = "drawcard",
  max_phase_use_time = 1,
  prompt = "#ofl__fenqi",
  can_use = function (self, player)
    return player:usedSkillTimes(fenqi.name, Player.HistoryPhase) == 0 and player:getMark("@ofl__xiaoxi") > 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@ofl__xiaoxi", 1)
    local cards = {}
    if table.contains(room.disabled_packs, Fk:cloneCard("at_one_fling").package.name) then
      cards = table.filter(room:prepareDeriveCards({
            { "at_one_fling", Card.Spade, 7 },
            { "at_one_fling", Card.Heart, 2 },
            { "at_one_fling", Card.Club, 12 },
            { "at_one_fling", Card.Diamond, 13 },
          },
          "ofl__fenqi_derivecards"
        ),
        function(id)
          return room:getCardArea(id) == Card.Void
        end
      )
    else
      cards = table.filter(room.void, function (id)
        return Fk:getCardById(id).trueName == "at_one_fling"
      end)
    end

    if #cards > 0 then
      room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, fenqi.name, nil, true, player)
    end
  end
})

return fenqi
