
local luoshen = fk.CreateSkill{
  name = "wzzz__luoshen",
}

Fk:loadTranslationTable{
  ["wzzz__luoshen"] = "洛神",
  [":wzzz__luoshen"] = "准备阶段，你可以进行判定并获得判定牌，当黑色判定牌生效后，你可以重复此流程。"..
  "本回合你的手牌上限+X（X为你本回合以此法获得的黑色牌数）",

  ["$wzzz__luoshen1"] = "采明珠，拾翠羽。",
  ["$wzzz__luoshen2"] = "灼若芙蕖出渌波，皎若皓月挂云间。",
}

luoshen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Start and player:hasSkill(luoshen.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    while true do
      local judge = {
        who = player,
        reason = luoshen.name,
        pattern = ".|.|^nocolor",
      }
      room:judge(judge)
      if judge.card == nil or judge.card.color ~= Card.Black or player.dead or
        not room:askToSkillInvoke(player, {
          skill_name = luoshen.name,
        }) then
        break
      end
    end
  end,
})

luoshen:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == luoshen.name and
      data.card and data.card.color ~= Card.NoColor and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, MarkEnum.AddMaxCardsInTurn, 1)
    room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, luoshen.name, nil, true, player)
  end,
})

luoshen:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      local card = Fk:getCardById(Fk:currentRoom().draw_pile[1] or 1)
      logic:judge({
        who = ai.player,
        reason = luoshen.name,
        pattern = ".",
      })
      if card then
        logic:moveCardTo(card, Card.PlayerHand, ai.player, fk.ReasonJustMove, self.skill_name, nil, true, ai.player)
      end
    end) >= -100
  end,
})

return luoshen
