local qumou = fk.CreateSkill {
  name = "mini__qumou",
}

Fk:loadTranslationTable {
  ["mini__qumou"] = "屈谋",
  [":mini__qumou"] = "出牌阶段开始时，你可以选择基本牌或普通锦囊牌，令你此回合使用的下三张该类型的牌无距离和次数限制，且可以多选择一个目标。" ..
      "若如此做，此阶段你使用另一种类型的牌后，此回合无法使用该类型的牌。",

  ["#mini__qumou-choice"] = "屈谋：你可选择一项，使用下三张该类型的牌无距离次数限制且可以多选择一个目标，<br/>使用另一种类型牌后，此回合无法使用该类型的牌",
  ["@mini__qumou_basic"] = "屈谋 基",
  ["@mini__qumou_trick"] = "屈谋 锦",
  ["#mini__qumou_trigger-choose"] = "屈谋：你可以为此%arg额外指定一个目标",
  ["@mini__qumou_prohibit-turn"] = "屈谋 禁用",

  ["$mini__qumou1"] = "困兽犹斗，困麟岂不竭力一搏？",
  ["$mini__qumou2"] = "尺蠖之屈，以求信也；龙蛇之蛰，以存身也。",
}

qumou:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qumou.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(
      player,
      {
        choices = { "basic", "trick", "Cancel" },
        skill_name = qumou.name,
        prompt = "#mini__qumou-choice",
      }
    )
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local type = event:getCostData(self).choice
    room:setPlayerMark(player, "mini__qumou_counter-phase", type)
    room:setPlayerMark(player, "@mini__qumou_" .. type, 3)
  end,
})

qumou:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("mini__qumou_counter-phase") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local record = player:getMark("mini__qumou_counter-phase")
    if (data.card.type == Card.TypeBasic and record == "trick") or
        (data.card:isCommonTrick() and record == "basic") then
      local room = player.room
      room:addTableMarkIfNeed(player, "@mini__qumou_prohibit-turn", record)
      room:setPlayerMark(player, "@mini__qumou_" .. record, 0)
    end
  end,
})

qumou:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return
        target == player and
        (
          (data.card.type == Card.TypeBasic and player:getMark("@mini__qumou_basic") > 0) or
          (data.card:isCommonTrick() and player:getMark("@mini__qumou_trick") > 0)
        )
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
    data.extra_data = data.extra_data or {}
    data.extra_data.mini__qumou = true
    player.room:removePlayerMark(player, "@mini__qumou_" .. data.card:getTypeString())
  end,
})

qumou:addEffect(fk.AfterCardTargetDeclared, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return
        target == player and
        #data:getExtraTargets({ bypass_times = true }) > 0 and
        data.extra_data and
        data.extra_data.mini__qumou
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(
      player,
      {
        targets = data:getExtraTargets({ bypass_times = true }),
        min_num = 1,
        max_num = 1,
        prompt = "#mini__qumou_trigger-choose:::" .. data.card:toLogString(),
        skill_name = qumou.name,
      }
    )
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    data:addTarget(to)
    room:sendLog {
      type = "#AddTargetsBySkill",
      from = player.id,
      to = { to.id },
      arg = qumou.name,
      arg2 = data.card:toLogString(),
    }
  end,
})

local qumouTmd = function(player, card)
  return
      card and
      (
        (card.type == Card.TypeBasic and player:getMark("@mini__qumou_basic") > 0) or
        (card:isCommonTrick() and player:getMark("@mini__qumou_trick") > 0)
      )
end

qumou:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return qumouTmd(player, card)
  end,
  bypass_times = function(self, player, skill, scope, card)
    return qumouTmd(player, card)
  end,
})

qumou:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("@mini__qumou_prohibit-turn") ~= 0 then
      for _, t in ipairs(player:getMark("@mini__qumou_prohibit-turn")) do
        if t == "basic" and card.type == Card.TypeBasic then return true
        elseif t == "trick" and card:isCommonTrick() then return true end
      end
    end
  end,
})

return qumou
