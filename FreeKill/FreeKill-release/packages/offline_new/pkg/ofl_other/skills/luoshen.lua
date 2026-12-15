
local luoshen = fk.CreateSkill{
  name = "ofl__luoshen",
}

Fk:loadTranslationTable{
  ["ofl__luoshen"] = "洛神",
  [":ofl__luoshen"] = "在判定阶段可进行判定，若为黑色花色则可收归手牌，直至出现红色花色。",

  ["#ofl__luoshen-prey"] = "洛神：是否获得判定牌？",
}

luoshen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoshen.name) and player.phase == Player.Judge
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    while true do
      local judge = {
        who = player,
        reason = luoshen.name,
        pattern = ".|.|black",
      }
      room:judge(judge)
      if judge.card == nil or judge.card.color == Card.Red or player.dead then
        break
      end
    end
  end,
})

luoshen:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == luoshen.name and not player.dead and
      data.card and data.card.color == Card.Black and player.room:getCardArea(data.card) == Card.Processing
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = luoshen.name,
      prompt = "#ofl__luoshen-prey",
    })
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, nil, player, luoshen.name)
  end,
})

local AI = Fk.Ltk.AI
luoshen:addAI(AI.reuse("luoshen", AI.InvokeStrategy))

return luoshen
