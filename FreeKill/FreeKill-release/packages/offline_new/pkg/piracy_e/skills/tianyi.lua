local tianyi = fk.CreateSkill({
  name = "ofl_ex2__tianyi",
})

Fk:loadTranslationTable{
  ["ofl_ex2__tianyi"] = "天义",
  [":ofl_ex2__tianyi"] = "出牌阶段限两次，你可以与一名角色拼点：若你赢，本回合你对其使用牌无距离次数限制；"..
  "若你没赢，本回合你使用的基本牌和普通锦囊牌额外指定该角色为目标。",

  ["#ofl_ex2__tianyi"] = "天义：与一名角色拼点，若赢，对其使用牌无距离次数限制，若没赢，基本牌和普通锦囊牌额外指定其为目标",

  ["$ofl_ex2__tianyi1"] = "还敢逞凶，太史子义在此！",
  ["$ofl_ex2__tianyi2"] = "男儿生于世，当以义为先！",
}

tianyi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl_ex2__tianyi",
  max_phase_use_time = 2,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return not player:isKongcheng() and player:usedSkillTimes(tianyi.name, Player.HistoryPhase) < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({target}, tianyi.name)
    if player.dead then return end
    if pindian.results[target].winner == player then
      room:addTableMark(player, "ofl_ex2__tianyi_win-turn", target)
    else
      room:addTableMark(player, "ofl_ex2__tianyi_lose-turn", target)
    end
  end,
})

tianyi:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark("ofl_ex2__tianyi_win-turn"), to)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark("ofl_ex2__tianyi_win-turn"), to)
  end,
})

tianyi:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      table.find(player:getTableMark("ofl_ex2__tianyi_lose-turn"), function (p)
        return table.contains(data:getExtraTargets({ bypass_distances = true }), p)
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(player:getTableMark("ofl_ex2__tianyi_lose-turn")) do
      if table.contains(data:getExtraTargets({ bypass_distances = true }), p) then
        room:doIndicate(player, { p })
        data:addTarget(p)
      end
    end
  end,
})

return tianyi
