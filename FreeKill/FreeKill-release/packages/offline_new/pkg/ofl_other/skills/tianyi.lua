local tianyi = fk.CreateSkill({
  name = "ofl_ex__tianyi",
})

Fk:loadTranslationTable{
  ["ofl_ex__tianyi"] = "天义",
  [":ofl_ex__tianyi"] = "出牌阶段限一次，你可以拼点：若你赢，你本回合使用【杀】无距离限制且次数上限+1，目标上限+1；"..
  "若你没赢，你本回合使用下一张牌时取消之，若此牌仅指定唯一目标，则令其摸两张牌。",

  ["#ofl_ex__tianyi"] = "天义：与一名角色拼点，若赢，你使用【杀】获得增益，若没赢，本回合取消使用的下张牌",
  ["@@ofl_ex__tianyi_lose-turn"] = "天义 没赢",
}

tianyi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_ex__tianyi",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(tianyi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({ target }, tianyi.name)
    if player.dead then return end
    if pindian.results[target].winner == player then
      room:addPlayerMark(player, "ofl_ex__tianyi_win-turn", 1)
    else
      room:addPlayerMark(player, "@@ofl_ex__tianyi_lose-turn", 1)
    end
  end,
})

tianyi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and player:getMark("ofl_ex__tianyi_win-turn") > 0 and scope == Player.HistoryPhase then
      return 1
    end
  end,
  bypass_distances =  function(self, player, skill)
    return skill.trueName == "slash_skill" and player:getMark("ofl_ex__tianyi_win-turn") > 0
  end,
  extra_target_func = function(self, player, skill)
    if skill.trueName == "slash_skill" and player:getMark("ofl_ex__tianyi_win-turn") > 0 then
      return 1
    end
  end,
})

tianyi:addEffect(fk.CardUsing, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@ofl_ex__tianyi_lose-turn") ~= 0
  end,
  on_cost = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl_ex__tianyi_lose-turn", 0)
    return true
  end,
  on_use = function(self, event, target, player, data)
    local onlyTarget
    if #(data.tos or {}) > 0 and data:isOnlyTarget(data.tos[1]) then
      onlyTarget = data.tos[1]
    end
    data:setNullified()
    if onlyTarget and onlyTarget:isAlive() then
      onlyTarget:drawCards(2, tianyi.name)
    end
  end,
})

return tianyi
