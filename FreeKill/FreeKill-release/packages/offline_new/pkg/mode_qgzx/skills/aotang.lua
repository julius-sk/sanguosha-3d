
local aotang = fk.CreateSkill {
  name = "aotang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["aotang"] = "熬汤",
  [":aotang"] = "锁定技，回合开始时，你令一名其他角色所有武将技能失效直到你的下个回合开始（不能连续指定同一名角色）。",

  ["#aotang-choose"] = "熬汤：令一名角色所有技能失效，直到你下个回合开始",
  ["@@aotang"] = "技能失效",
}

aotang:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(aotang.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p ~= player:getMark("aotang-turn")
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    table.removeOne(targets, player:getMark("aotang-turn"))
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#aotang-choose",
      skill_name = aotang.name,
      cancelable = false,
    })[1]
    room:setPlayerMark(player, aotang.name, to)
    room:addPlayerMark(to, "@@aotang", 1)
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark(aotang.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player:getMark(aotang.name), "@@aotang", 1)
    room:setPlayerMark(player, "aotang-turn", player:getMark(aotang.name))
    room:setPlayerMark(player, aotang.name, 0)
  end,
})

aotang:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@@aotang") > 0 and skill:isPlayerSkill(from)
  end,
})

return aotang
