local gusuan = fk.CreateSkill {
  name = "ofl__gusuan",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["ofl__gusuan"] = "股算",
  [":ofl__gusuan"] = "觉醒技，当〖割圆〗记录过三组完全不同的目标且因此弃置的牌少于四张时，你摸五张牌，选择两名其他角色与你的距离互相为1，" ..
  "令你对距离1以内的角色使用牌无次数限制。",

  ["#ofl__gusuan-choose"] = "股算：选择两名其他角色，你与其距离互相视为1",
  ["@[list]ofl__gusuan"] = "股算",
}

gusuan:addEffect(fk.AfterSkillEffect, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gusuan.name) and data.skill.name == "ofl__geyuan" and
      player:usedSkillTimes(gusuan.name, Player.HistoryGame) == 0
  end,
  can_wake = function (self, event, target, player, data)
    local dat = player:getTableMark(gusuan.name)
    if #dat > 2 then
      for i = 1, #dat do
        for j = i + 1, #dat do
          if not table.hasIntersection(dat[i][1], dat[j][1]) then
            for k = j + 1, #dat do
              if not table.hasIntersection(dat[i][1], dat[k][1]) and
                not table.hasIntersection(dat[j][1], dat[k][1]) and
                dat[i][2] + dat[j][2] + dat[k][2] < 4 then
                return true
              end
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(5, gusuan.name)
    if player.dead then return end
    if #room:getOtherPlayers(player, false) > 0 then
      local tos = room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 2,
        max_num = 2,
        prompt = "#ofl__gusuan-choose",
        skill_name = gusuan.name,
        cancelable = false,
      })
      local mark = player:getTableMark("@[list]ofl__gusuan")
      table.insertTableIfNeed(mark, tos)
      room:setPlayerMark(player, "@[list]ofl__gusuan", mark)
    end
    room:setPlayerMark(player, "ofl__gusuan-noclear", 1)
  end,
})

gusuan:addEffect("distance", {
  fixed_func = function (self, from, to, card)
    if table.contains(from:getTableMark("@[list]ofl__gusuan"), to) or
      table.contains(to:getTableMark("@[list]ofl__gusuan"), from) then
      return 1
    end
  end,
})

gusuan:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("ofl__gusuan-noclear") > 0 and card and to and
      player:compareDistance(to, 1, "<=")
  end,
})

return gusuan
