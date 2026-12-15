
local qiangwu = fk.CreateSkill {
  name = "ty_m__qiangwu",
}

Fk:loadTranslationTable{
  ["ty_m__qiangwu"] = "枪舞",
  [":ty_m__qiangwu"] = "出牌阶段限一次，你可以进行判定并获得生效的判定牌，然后本回合你使用点数不大于判定结果的【杀】无距离限制，"..
  "点数不小于判定结果的【杀】无次数限制。",

  ["#ty_m__qiangwu"] = "枪舞：进行判定并获得判定牌，根据点数本回合使用【杀】获得增益",
  ["@ty_m__qiangwu-turn"] = "枪舞",

  ["$ty_m__qiangwu1"] = "父亲未尽之业，由我继续！",
  ["$ty_m__qiangwu2"] = "咆哮沙场，万夫不敌！",
}

qiangwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#qiangwu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(qiangwu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local judge = {
      who = player,
      reason = qiangwu.name,
      pattern = ".",
    }
    room:judge(judge)
    if judge.card and not player.dead then
      room:setPlayerMark(player, "@ty_m__qiangwu-turn", judge.card.number)
    end
  end,
})

qiangwu:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == qiangwu.name and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, nil, player, qiangwu.name)
  end,
})

qiangwu:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@ty_m__qiangwu-turn") > 0 and
      data.card.trueName == "slash" and data.card.number >= player:getMark("@ty_m__qiangwu-turn")
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

qiangwu:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card)
    local number = player:getMark("@ty_m__qiangwu-turn")
    if number ~= 0 then
      return card:matchVSPattern("slash|" .. tostring(number) .. "~13")
    end
  end,
  bypass_distances = function (self, player, skill, card)
    local number = player:getMark("@ty_m__qiangwu-turn")
    if number ~= 0 then
      return card:matchVSPattern("slash|1~" .. tostring(number))
    end
  end
})

return qiangwu
