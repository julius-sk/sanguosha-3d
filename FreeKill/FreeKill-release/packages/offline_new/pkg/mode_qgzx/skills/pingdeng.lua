
local pingdeng = fk.CreateSkill {
  name = "pingdeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["pingdeng"] = "平等",
  [":pingdeng"] = "锁定技，你死亡时，你对一名体力值最高的其他角色造成2点属性伤害，然后再对一名体力值最高的其他角色造成1点属性伤害。",

  ["#pingdeng-choose"] = "平等：对一名其他角色造成%arg点属性伤害",

  ["$pingdeng"] = "众生平等，你也难逃此法！",
}

pingdeng:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingdeng.name, false, true) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local natures = {}
    for k, _ in pairs(Fk.damage_nature) do
      if k ~= fk.NormalDamage then
        table.insert(natures, k)
      end
    end
    for i = 2, 1, -1 do
      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return table.every(room:getOtherPlayers(player, false), function (q)
          return p.hp >= q.hp
        end)
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#pingdeng-choose:::"..i,
          skill_name = pingdeng.name,
          cancelable = false,
        })[1]
        room:damage{
          from = player,
          to = to,
          damage = i,
          damageType = #natures > 0 and room:tableRandomPick(natures) or fk.NormalDamage,
          skillName = pingdeng.name,
        }
      else
        return
      end
    end
  end,
})

return pingdeng
