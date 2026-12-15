
local dayuand = fk.CreateSkill({
  name = "dayuand",
})

Fk:loadTranslationTable{
  ["dayuand"] = "大愿",
  [":dayuand"] = "当一张判定牌生效前，你可以指定该判定牌的点数和花色。",

  ["#dayuand-invoke"] = "大愿：你可以指定 %dest 的“%arg”判定点数和花色",
  ["#dayuand-suit"] = "大愿：选择 %dest 的“%arg”判定花色",
  ["#dayuand-number"] = "大愿：选择 %dest 的“%arg”判定点数",

  ["$dayuand"] = "地狱众生，发愿救度。",
}

dayuand:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(dayuand.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = dayuand.name,
      prompt = "#dayuand-invoke::"..target.id..":"..data.reason,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local numbers = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }
    local suit = room:askToChoice(player, {
      skill_name = dayuand.name,
      choices = suits,
      prompt = "#dayuand-suit::"..target.id..":"..data.reason,
    })
    local number = room:askToChoice(player, {
      skill_name = dayuand.name,
      choices = numbers,
      prompt = "#dayuand-number::"..target.id..":"..data.reason,
    })
    local new_card = Fk:cloneCard(data.card.name, table.indexOf(suits, suit), table.indexOf(numbers, number))
    new_card.id = data.card.id
    new_card.skillName = dayuand.name
    data.card = new_card
    room:sendLog{
      type = "#ChangedJudge",
      from = player.id,
      to = { data.who.id },
      arg2 = new_card:toLogString(),
      arg = dayuand.name,
    }
  end,
})

return dayuand
