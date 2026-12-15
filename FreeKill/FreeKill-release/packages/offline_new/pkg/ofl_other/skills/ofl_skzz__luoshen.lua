
local luoshen = fk.CreateSkill{
  name = "ofl_skzz__luoshen",
}

Fk:loadTranslationTable{
  ["ofl_skzz__luoshen"] = "洛神",
  [":ofl_skzz__luoshen"] = "准备阶段，你可以进行判定，然后获得生效后的判定牌。若此牌为黑色，你可以重复此流程（获得的牌本回合使用无次数限制）。",

  ["@@ofl_skzz__luoshen-inhand-turn"] = "洛神",

  ["$ofl_skzz__luoshen1"] = "时仿佛以遥见兮，精晈晈以往来。",
  ["$ofl_skzz__luoshen2"] = "载太华之玉女兮，召洛浦之宓妃。",
}

luoshen:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luoshen.name) and player.phase == Player.Start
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
      if not judge:matchPattern() or player.dead or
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
      player.room:getCardArea(data.card) == Card.Processing and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, nil, player, luoshen.name, "@@ofl_skzz__luoshen-inhand-turn")
  end,
})

luoshen:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@ofl_skzz__luoshen-inhand-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

luoshen:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and card:getMark("@@ofl_skzz__luoshen-inhand-turn") > 0
  end,
})

return luoshen
