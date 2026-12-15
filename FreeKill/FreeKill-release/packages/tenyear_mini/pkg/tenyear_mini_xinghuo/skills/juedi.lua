
local juedi = fk.CreateSkill {
  name = "ty_m__juedi",
}

Fk:loadTranslationTable{
  ["ty_m__juedi"] = "绝地",
  [":ty_m__juedi"] = "准备阶段，若你有“引兵”牌，你可以选择一项：1.移去“引兵”牌，然后将手牌摸至体力上限；"..
  "2.令一名体力值小于等于你的一名其他角色回复1点体力，然后该角色获得“引兵”牌并摸等量的牌。",

  ["#ty_m__juedi-choice"] = "绝地：你可以选择一项",
  ["ty_m__juedi_draw"] = "移去“引兵”牌，将手牌摸至体力上限",
  ["ty_m__juedi_recover"] = "令一名其他角色回复1点体力，其获得“引兵”牌并摸等量牌",

  ["$ty_m__juedi1"] = "",
  ["$ty_m__juedi2"] = ""
}

juedi:addAuxActiveSkill("#ty_m__juedi_active", {
  card_num = 0,
  min_target_num = 0,
  max_target_num = 1,
  interaction = UI.OptionBox { options = { "ty_m__juedi_draw", "ty_m__juedi_recover" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and to_select.hp <= player.hp
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets == 0 then
      return { "ty_m__juedi_draw" }
    else
      return { "ty_m__juedi_recover" }
    end
  end,
})

juedi:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juedi.name) and player.phase == Player.Start and
      #player:getPile("yinbing") > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ty_m__juedi_active",
      prompt = "#ty_m__juedi-choice",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if to then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = juedi.name,
      }
      local n = #player:getPile("yinbing")
      if to.dead or n == 0 then return end
      room:moveCardTo(player:getPile("yinbing"), Card.PlayerHand, to, fk.ReasonJustMove, juedi.name, nil, true, player)
      if to.dead then return end
      to:drawCards(n, juedi.name)
    else
      room:moveCardTo(player:getPile("yinbing"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, juedi.name, nil, true, player)
      local x = player.maxHp - player:getHandcardNum()
      if x > 0 and not player.dead then
        player:drawCards(x, juedi.name)
      end
    end
  end,
})

return juedi
