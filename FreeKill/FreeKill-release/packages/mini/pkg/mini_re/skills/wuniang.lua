local wuniang = fk.CreateSkill {
  name = "mini__wuniang",
}

Fk:loadTranslationTable{
  ["mini__wuniang"] = "武娘",
  [":mini__wuniang"] = "当你使用或打出【杀】时，你可以获得一名其他角色区域内的一张牌，若如此做，其摸一张牌，关索也摸一张牌。",

  ["#mini__wuniang-choose"] = "武娘：获得一名角色区域内一张牌，其摸一张牌，关索摸一张牌",

  ["$mini__wuniang1"] = "动若脱兔，静若处子。",
  ["$mini__wuniang2"] = "姝容俏丽，芳勇绝伦。",
}

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuniang.name) and data.card.trueName == "slash" and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isAllNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isAllNude()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#mini__wuniang-choose",
      skill_name = wuniang.name,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "hej",
      skill_name = wuniang.name,
    })
    room:obtainCard(player, id, false, fk.ReasonPrey, player, wuniang.name)
    if not to.dead then
      to:drawCards(1, wuniang.name)
    end
    for _, p in ipairs(room:getAlivePlayers()) do
      if (string.find(p.general, "guansuo") or string.find(p.deputyGeneral, "guansuo")) and not p.dead then
        p:drawCards(1, wuniang.name)
      end
    end
  end,
}

wuniang:addEffect(fk.CardUsing, spec)
wuniang:addEffect(fk.CardResponding, spec)

return wuniang
