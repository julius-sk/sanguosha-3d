
local leifu = fk.CreateSkill {
  name = "leifu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["leifu"] = "雷缚",
  [":leifu"] = "锁定技，你的回合结束时，横置一名其他角色。",

  ["#leifu-choose"] = "雷缚：横置一名其他角色",

  ["$leifu"] = "术法诅咒，显灵加威。",
}

leifu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(leifu.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p.chained
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p.chained
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = leifu.name,
      prompt = "#leifu-choose",
      cancelable = false,
    })[1]
    to:setChainState(true)
  end,
})

local AI = Fk.Ltk.AI
leifu:addAI(AI.reuse("jieying", AI.InvokeStrategy))

return leifu
