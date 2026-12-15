
local yifu = fk.CreateSkill {
  name = "ofl__weisi_yifu&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_yifu&"] = "衣服",
  [":ofl__weisi_yifu&"] = "当你成为【杀】的目标时，你可以进行判定，若判定结果与此【杀】花色一致，则此【杀】无效。",

  ["#ofl__weisi_yifu-invoke"] = "衣服：你可以判定，若结果为%arg，则此【杀】无效",
}

yifu:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and
      table.contains(player:getTableMark("@[ofl__weisi]"), yifu.name) and
      data.card.trueName == "slash"
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yifu.name,
      prompt = "#ofl__weisi_yifu-invoke:::"..data.card:getSuitString(true),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pattern = ".|.|"..data.card:getSuitString()
    if data.card.suit == Card.NoSuit then
      pattern = "false"
    end
    local judge = {
      who = player,
      reason = yifu.name,
      pattern = pattern,
    }
    room:judge(judge)
    if judge:matchPattern() then
      data:setNullified(player)
    end
  end,
})

return yifu
