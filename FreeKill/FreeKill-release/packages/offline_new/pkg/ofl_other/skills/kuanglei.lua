
local kuanglei = fk.CreateSkill {
  name = "kuanglei",
  tags = { Skill.Compulsory },
  related_skills = { "ex__leiji" },
}

Fk:loadTranslationTable{
  ["kuanglei"] = "狂雷",
  [":kuanglei"] = "锁定技，你成为其他角色伤害牌的目标时，除非其交给你一张牌，否则其判定一次〖雷击〗。",

  ["#kuanglei-give"] = "狂雷：交给 %src 一张牌，否则你进行“雷击”判定",
}

kuanglei:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuanglei.name) and
      data.card.is_damage_card and data.from and data.from ~= player and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.from } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(data.from, {
      min_num = 1,
      max_num = 1,
      skill_name = kuanglei.name,
      include_equip = true,
      cancelable = true,
      prompt = "#kuanglei-give:"..player.id,
    })
    if #card > 0 then
      room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, kuanglei.name, nil, false, data.from)
    else
      local judge = {
        who = data.from,
        reason = "ex__leiji",
        pattern = {
          [".|.|spade,club"] = "good",
          [".|.|spade"] = "spade",
          [".|.|club"] = "club",
          ["else"] = "bad"
        },
      }
      room:judge(judge)
      if not judge.results then return false end
      if table.contains(judge.results, "spade") then
        if not data.from.dead then
          room:damage{
            from = player,
            to = data.from,
            damage = 2,
            damageType = fk.ThunderDamage,
            skillName = "ex__leiji",
          }
        end
      elseif table.contains(judge.results, "club") then
        if player:isWounded() and not player.dead then
          room:recover{
            who = player,
            num = 1,
            recoverBy = player,
            skillName = "ex__leiji",
          }
        end
        if not data.from.dead then
          room:damage{
            from = player,
            to = data.from,
            damage = 1,
            damageType = fk.ThunderDamage,
            skillName = "ex__leiji",
          }
        end
      end
    end
  end,
})

return kuanglei
