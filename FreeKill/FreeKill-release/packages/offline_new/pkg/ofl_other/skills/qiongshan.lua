
local qiongshan = fk.CreateSkill({
  name = "qiongshan",
})

Fk:loadTranslationTable{
  ["qiongshan"] = "穹闪",
  [":qiongshan"] = "每轮限一次，其他角色判定生效前，你可以获得此判定牌并声明此次判定的花色、点数。",

  ["#qiongshan-invoke"] = "穹闪：你可以获得 %dest 的“%arg”判定牌，并声明此次判定的花色、点数",
  ["#qiongshan-suit"] = "穹闪：选择 %dest 的“%arg”判定花色",
  ["#qiongshan-number"] = "穹闪：选择 %dest 的“%arg”判定点数",
}

qiongshan:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(qiongshan.name) and
      player:usedSkillTimes(qiongshan.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qiongshan.name,
      prompt = "#qiongshan-invoke::"..target.id..":"..data.reason,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.card and room:getCardArea(data.card) == Card.Processing then
      room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, qiongshan.name, nil, true, player)
      if player.dead then return end
    end
    local suits = { "log_spade", "log_club", "log_heart", "log_diamond" }
    local numbers = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K" }
    local suit = room:askToChoice(player, {
      skill_name = qiongshan.name,
      choices = suits,
      prompt = "#qiongshan-suit::"..target.id..":"..data.reason,
    })
    local number = room:askToChoice(player, {
      skill_name = qiongshan.name,
      choices = numbers,
      prompt = "#qiongshan-number::"..target.id..":"..data.reason,
    })
    local new_card = Fk:cloneCard(data.card.name, table.indexOf(suits, suit), table.indexOf(numbers, number))
    new_card.id = data.card.id
    new_card.skillName = qiongshan.name
    data.card = new_card
    room:sendLog{
      type = "#ChangedJudge",
      from = player.id,
      to = { data.who.id },
      arg2 = new_card:toLogString(),
      arg = qiongshan.name,
    }
  end,
})

return qiongshan
