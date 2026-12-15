
local dimeng = fk.CreateSkill{
  name = "ofl_ex2__dimeng",
}

Fk:loadTranslationTable {
  ["ofl_ex2__dimeng"] = "缔盟",
  [":ofl_ex2__dimeng"] = "出牌阶段限一次，你可以令两名角色交换手牌，若这两名角色手牌数之差大于你的体力，你结束出牌阶段并将本回合弃牌阶段改为摸牌阶段。",

  ["#ofl_ex2__dimeng"] = "缔盟：令两名角色交换手牌",

  ["$ofl_ex2__dimeng1"] = "江东强固，将军何不与吾主并力。",
  ["$ofl_ex2__dimeng2"] = "时不我待，愿主公早定大计。",
}

dimeng:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_ex2__dimeng",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(dimeng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected > 1 then return end
    if #selected == 0 then
      return true
    else
      return not (to_select:isKongcheng() and selected[1]:isKongcheng())
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local yes = math.abs(effect.tos[1]:getHandcardNum() - effect.tos[2]:getHandcardNum()) > player.hp
    room:swapAllCards(player, effect.tos, dimeng.name)
    if yes and not player.dead then
      room:setPlayerMark(player, "ofl_ex2__dimeng-turn", 1)
      player:endPlayPhase()
    end
  end,
})

dimeng:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("ofl_ex2__dimeng-turn") > 0 and data.phase == Player.Discard
  end,
  on_refresh = function(self, event, target, player, data)
    data.phase = Player.Draw
  end,
})

return dimeng
