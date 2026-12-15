
local lunhui = fk.CreateSkill {
  name = "lunhui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["lunhui"] = "轮回",
  [":lunhui"] = "锁定技，准备阶段，若你的体力值小于等于2，则你与一名场上除你以外体力最高且大于2的敌方角色交换体力值。",

  ["#lunhui-choose"] = "轮回：与一名角色交换体力值",

  ["$lunhui"] = "轮回反复，此法无解。",
}

lunhui:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lunhui.name) and player.phase == Player.Start and
      player.hp < 3 and
      table.find(player:getEnemies(), function (p)
        return p.hp > 2
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player:getEnemies(), function (p)
      return p.hp > 2 and
        table.every(player:getEnemies(), function (q)
          return p.hp >= q.hp
        end)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#lunhui-choose",
      skill_name = lunhui.name,
      cancelable = false,
    })[1]
    room:broadcastPlaySound("./audio/system/losehp")
    local n1, n2 = math.min(to.hp, player.maxHp), math.min(player.hp, to.maxHp)
    room:setPlayerProperty(player, "hp", n1)
    room:setPlayerProperty(to, "hp", n2)
  end,
})

return lunhui
