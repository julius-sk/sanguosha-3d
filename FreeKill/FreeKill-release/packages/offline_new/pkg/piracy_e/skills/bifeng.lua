
local bifeng = fk.CreateSkill {
  name = "ofl__bifeng",
}

Fk:loadTranslationTable{
  ["ofl__bifeng"] = "避锋",
  [":ofl__bifeng"] = "当你成为【杀】或普通锦囊牌的目标时，你可以翻面并取消之。若你因此将武将牌翻至正面，你失去1点体力。",

  ["#ofl__bifeng-invoke"] = "避锋：你可以翻面，取消 %dest 对你使用的%arg",
}

bifeng:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bifeng.name) and not data.cancelled and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = bifeng.name,
      prompt = "#ofl__bifeng-invoke::"..data.from.id..":"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:cancelCurrentTarget()
    local yes1 = not player.faceup
    local yes2 = player:turnOver()
    if yes1 and yes2 and not player.dead then
      room:loseHp(player, 1, bifeng.name)
    end
  end,
})

return bifeng
