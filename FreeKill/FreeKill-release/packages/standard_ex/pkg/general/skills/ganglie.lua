
local ganglie = fk.CreateSkill{
  name = "ex__ganglie",
}

Fk:loadTranslationTable{
  ["ex__ganglie"] = "刚烈",
  [":ex__ganglie"] = "当你受到1点伤害后，你可以判定，若结果为：红色，你对来源造成1点伤害；黑色，你弃置其一张牌。",

  ["#ex__ganglie-invoke"] = "刚烈：是否对 %dest 发动“刚烈”进行判定，红色对其造成伤害，黑色弃置其牌",

  ["$ex__ganglie1"] = "哪个敢动我！",
  ["$ex__ganglie2"] = "伤我者，十倍奉还！",
}

ganglie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if data.from and not data.from.dead then
      if room:askToSkillInvoke(player, {
        skill_name = ganglie.name,
        prompt = "#ex__ganglie-invoke::"..data.from.id,
      }) then
        event:setCostData(self, { tos = { data.from } })
        return true
      end
    else
      return room:askToSkillInvoke(player, {
        skill_name = ganglie.name,
      })
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = ganglie.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    if not data.from or data.from.dead or judge.card == nil then return end
    if judge.card.color == Card.Red then
      room:damage{
        from = player,
        to = data.from,
        damage = 1,
        skillName = ganglie.name,
      }
    elseif judge.card.color == Card.Black and not data.from:isNude() and not player.dead then
      if data.from == player then
      player.room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = ganglie.name,
        cancelable = false,
      })
      else
        local id = room:askToChooseCard(player, {
          target = data.from,
          flag = "he",
          skill_name = ganglie.name
        })
        room:throwCard(id, ganglie.name, data.from, player)
      end
    end
  end
})

return ganglie
