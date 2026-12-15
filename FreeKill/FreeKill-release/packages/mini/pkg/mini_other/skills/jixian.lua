
local jixian = fk.CreateSkill {
  name = "mini__jixian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__jixian"] = "极限",
  [":mini__jixian"] = "锁定技，每当〖函数〗触发摸牌或〖几何〗触发后，你获得1枚“极限”标记；"..
  "阶段变化时，如果标记达到3枚，你可以移去所有标记，对一名其他角色造成1点伤害。",

  ["@mini__jixian"] = "极限",
  ["#mini__jixian-choose"] = "极限：你可以移去所有“极限”标记，对一名其他角色造成1点伤害",
}

jixian:addEffect(fk.AfterSkillEffect, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jixian.name) and
      (data.skill.name == "mini__jihe" or data.skill.name == "mini__hanshu")
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__jixian", 1)
  end,
})

jixian:addEffect(fk.EventPhaseChanging, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(jixian.name) and
      player:getMark("@mini__jixian") > 2 and not data.skipped and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      skill_name = jixian.name,
      prompt = "#mini__jixian-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@mini__jixian", 0)
    room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      skillName = jixian.name,
    }
  end,
})

return jixian
