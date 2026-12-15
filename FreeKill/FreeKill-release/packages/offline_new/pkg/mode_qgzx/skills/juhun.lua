
local juhun = fk.CreateSkill {
  name = "ofl_qg__juhun",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__juhun"] = "拘魂",
  [":ofl_qg__juhun"] = "锁定技，结束阶段，你令一名其他角色的武将牌翻面或横置。",

  ["#ofl_qg__juhun-choose"] = "拘魂：令一名其他角色翻面或横置",

  ["$ofl_qg__juhun"] = "勾魂索命，拘魄入狱。",
}

juhun:addAuxActiveSkill("#ofl_qg__juhun_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox { options = { "turnOver", "chained" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets)
    if #selected_targets == 1 then
      if selected_targets[1].chained then
        return { "turnOver" }
      else
        return { "turnOver", "chained" }
      end
    end
    return { }
  end,
})

juhun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juhun.name) and player.phase == Player.Finish and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl_qg__juhun_active",
      prompt = "#ofl_qg__juhun-choose",
      cancelable = false,
    })
    if success and dat then
      room:doIndicate(player, dat.targets)
      if dat.interaction == "turnOver" then
        dat.targets[1]:turnOver()
      else
        dat.targets[1]:setChainState(true)
      end
    end
  end,
})

return juhun
