
local ganglie = fk.CreateSkill {
  name = "wzzz__ganglie",
}

Fk:loadTranslationTable{
  ["wzzz__ganglie"] = "刚烈",
  [":wzzz__ganglie"] = "当你受到伤害后，你可以选择一名其他角色并进行判定，若结果为：红色，你对其造成1点伤害；黑色，你弃置其一张牌。",

  ["#wzzz__ganglie-choose"] = "刚烈：选择一名角色，你进行判定",

  ["$wzzz__ganglie1"] = "征战沙场，哪有不受伤的道理！",
  ["$wzzz__ganglie2"] = "敌破我身，我致敌损！",
}

ganglie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(ganglie.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#wzzz__ganglie-choose",
      skill_name = ganglie.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local judge = {
      who = player,
      reason = ganglie.name,
      pattern = ".|.|^nosuit",
    }
    room:judge(judge)
    if to.dead then return end
    if judge.card.color == Card.Red then
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = ganglie.name,
      }
    elseif judge.card.color == Card.Black and not to:isNude() and not player.dead then
      local cid = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = ganglie.name,
      })
      room:throwCard(cid, ganglie.name, to, player)
    end
  end,
})

return ganglie
