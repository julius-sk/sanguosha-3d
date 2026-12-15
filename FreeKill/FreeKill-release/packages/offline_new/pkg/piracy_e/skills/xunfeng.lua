
local xunfeng = fk.CreateSkill{
  name = "ofl__xunfeng",
}

Fk:loadTranslationTable{
  ["ofl__xunfeng"] = "迅锋",
  [":ofl__xunfeng"] = "你使用牌可以额外指定与你距离1以内的角色为目标；你于回合外使用或打出牌后，你可以令一名本回合未以此法选择过的角色摸一张牌。",

  ["#ofl__xunfeng-choose"] = "迅锋：你可以为此%arg选择与你距离1以内的角色为额外目标",
  ["#ofl__xunfeng-draw"] = "迅锋：你可以令一名角色摸一张牌",
}

xunfeng:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xunfeng.name) and
      table.find(player.room.alive_players, function (p)
        return p:compareDistance(player, 1, "<=") and table.contains(data:getExtraTargets(), p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return p:compareDistance(player, 1, "<=") and table.contains(data:getExtraTargets(), p)
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 10,
      targets = targets,
      skill_name = xunfeng.name,
      prompt = "#ofl__xunfeng-choose:::"..data.card:toLogString(),
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xunfeng.name) and player.room:getCurrent() ~= player and
      table.find(player.room.alive_players, function (p)
        return not table.contains(player:getTableMark("ofl__xunfeng-turn"), p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return not table.contains(player:getTableMark("ofl__xunfeng-turn"), p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = xunfeng.name,
      prompt = "#ofl__xunfeng-draw",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:addTableMark(player, "ofl__xunfeng-turn", to)
    to:drawCards(1, xunfeng.name)
  end,
}
xunfeng:addEffect(fk.CardUseFinished, spec)
xunfeng:addEffect(fk.CardRespondFinished, spec)

return xunfeng
