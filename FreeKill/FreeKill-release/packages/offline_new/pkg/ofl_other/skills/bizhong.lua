
local bizhong = fk.CreateSkill {
  name = "bizhong",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["bizhong"] = "蔽众",
  [":bizhong"] = "教主技，你杀死失心不会受到惩罚；游戏开始时，你可以选择一名非失心的其他角色，观看其身份牌，" ..
  "并令其成为失心，然后你可以任意交换所有失心角色的身份牌。",

  ["#bizhong-choose"] = "蔽众：令一名角色成为失心，然后任意交换所有失心角色的身份牌",
  ["#bizhong-ask"] = "蔽众：分配失心角色的身份牌",
}

bizhong:addAuxActiveSkill("#bizhong_active", {
  card_num = 0,
  target_num = 1,
  interaction = function (self, player)
    return UI.ComboBox { choices = self.roles }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and table.contains(self.targets, to_select)
  end,
})

bizhong:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bizhong.name) and
      player.room:getGameMode().name == "insanity_mode" and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getMark("@!insane-noclear") == 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getMark("@!insane-noclear") == 0
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#bizhong-choose",
      skill_name = bizhong.name,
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
    room:setPlayerMark(to, "@!insane-noclear", 1)
    local targets, roles = {}, {}
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@!insane-noclear") ~= 0 then
        table.insert(targets, p)
        table.insert(roles, p.role)
      end
    end
    while #roles > 0 do
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "#bizhong_active",
        prompt = "#bizhong-ask",
        cancelable = false,
        extra_data = {
          targets = targets,
          roles = roles,
        }
      })
      if not (success and dat) then
        dat = {}
        dat.targets = { targets[1] }
        dat.interaction = roles[1]
      end
      dat.targets[1].role = dat.interaction
      room:changeRole(dat.targets[1], dat.interaction)
      table.removeOne(targets, dat.targets[1])
      table.removeOne(roles, dat.interaction)
    end
  end,
})

return bizhong
