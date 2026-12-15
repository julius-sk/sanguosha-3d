
local funu = fk.CreateSkill {
  name = "funu",
  tags = { "Confront" },
}

Fk:loadTranslationTable{
  ["funu"] = "伏弩",
  [":funu"] = "<a href='ctzy__confront'>对弈技</a>，你使用的【万箭齐发】可以额外结算一次。",

  ["#funu-invoke"] = "伏弩：你可以令此%arg额外结算一次",
}

funu:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(funu.name) and
      #player.room:getAlivePlayers(false) == 2 and data.card.name == "archery_attack"
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = funu.name,
      prompt = "#funu-invoke:::"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    data.additionalEffect = (data.additionalEffect or 0) + 1
  end,
})

return funu
