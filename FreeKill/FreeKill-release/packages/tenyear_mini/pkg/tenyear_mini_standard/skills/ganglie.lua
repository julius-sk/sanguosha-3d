
local ganglie = fk.CreateSkill{
  name = "ty_m__ganglie",
}

Fk:loadTranslationTable{
  ["ty_m__ganglie"] = "刚烈",
  [":ty_m__ganglie"] = "当你受到1点伤害后，你可以进行判定，若结果为：红色，你对伤害来源造成1点伤害；黑色，你弃置其一张牌并摸一张牌。",

  ["$ty_m__ganglie1"] = "",
  ["$ty_m__ganglie2"] = "",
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
    if judge.card.color == Card.Red then
      if data.from and not data.from.dead then
        room:damage{
          from = player,
          to = data.from,
          damage = 1,
          skillName = ganglie.name,
        }
      end
    elseif judge.card.color == Card.Black and not player.dead then
      if data.from and not data.from:isNude() then
        local cid = room:askToChooseCard(player, {
          target = data.from,
          flag = "he",
          skill_name = ganglie.name
        })
        room:throwCard(cid, ganglie.name, data.from, player)
        if player.dead then return end
      end
      player:drawCards(1, ganglie.name)
    end
  end
})

return ganglie
