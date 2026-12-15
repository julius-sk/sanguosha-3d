local shuangrui = fk.CreateSkill {
  name = "sxfy__shuangrui",
}

Fk:loadTranslationTable{
  ["sxfy__shuangrui"] = "双锐",
  [":sxfy__shuangrui"] = "准备阶段，你可以将至少一张手牌当【杀】使用，若存在与你手牌数相同的目标角色，此【杀】不可被响应。",

  ["#sxfy__shuangrui-invoke"] = "双锐：你可以将至少一张手牌当【杀】使用，有目标手牌数与你相同，则此【杀】不可响应",
}

shuangrui:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.phase == Player.Start and
      #player:getHandlyIds() > 0 and
      player:hasSkill(shuangrui.name) and
      player:canUse(Fk:cloneCard("slash"), { bypass_times = true })
  end,
  on_cost = function(self, event, target, player, data)
    local use = player.room:askToUseVirtualCard(
      player,
      {
        name = "slash",
        skill_name = shuangrui.name,
        prompt = "#sxfy__shuangrui-invoke",
        cancelable = true,
        card_filter = {
          n = { 1, 999 },
          cards = player:getHandlyIds(),
        },
        skip = true,
      }
    )

    if use then
      event:setCostData(self, { use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).use

    use.extra_data = use.extra_data or {}
    use.extra_data.sxfyShuangruiUser = player
    room:useCard(use)
  end,
})

shuangrui:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.card.trueName == "slash" and data.extra_data and
      data.extra_data.sxfyShuangruiUser == player and
      table.find(data.tos, function(p) return p:getHandcardNum() == player:getHandcardNum() end)
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

return shuangrui
