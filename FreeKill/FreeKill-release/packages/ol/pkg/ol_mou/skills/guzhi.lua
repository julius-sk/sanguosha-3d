
local guzhi = fk.CreateSkill{
  name = "guzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["guzhi"] = "固志",
  [":guzhi"] = "锁定技，结束阶段或你受到伤害后，你令一名角色下X次摸牌时摸牌数+1或-1（X为你本回合发动〖虑定〗的次数且至少为1）。",

  ["#guzhi-choose"] = "固志：令一名角色下%arg次摸牌时摸牌数+1或-1",
  ["@guzhi"] = "固志 摸牌",

  ["$guzhi1"] = "",
  ["$guzhi2"] = "",
}

guzhi:addAuxActiveSkill("#guzhi_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox { options = { "+1", "-1" }, direct_send = true },
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets == 1 then
      return { "+1", "-1" }
    end
    return {}
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
})

---@type TrigSkelSpec<TrigFunc>
local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = math.max(1, player:usedSkillTimes("lvding", Player.HistoryTurn))
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#guzhi_active",
      prompt = "#guzhi-choose:::"..n,
    })
    if not (success and dat) then
      dat = {}
      dat.targets = { player }
      dat.interaction = "+1"
    end
    local mark = dat.targets[1]:getMark("@guzhi")
    if dat.interaction == "+1" then
      mark = mark + n
    else
      mark = mark - n
    end
    room:setPlayerMark(dat.targets[1], "@guzhi", mark)
  end,
}

guzhi:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guzhi.name)
  end,
  on_use = spec.on_use,
})

guzhi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guzhi.name) and player.phase == Player.Finish
  end,
  on_use = spec.on_use,
})

guzhi:addEffect(fk.BeforeDrawCard, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@guzhi") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local mark = player:getMark("@guzhi")
    if mark > 0 then
      data.num = data.num + 1
      mark = mark - 1
    else
      data.num = data.num - 1
      mark = mark + 1
    end
    player.room:setPlayerMark(player, "@guzhi", mark)
  end,
})

return guzhi
