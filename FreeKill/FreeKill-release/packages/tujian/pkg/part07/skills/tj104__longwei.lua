-- General: 界赵云 (tj104__jiezhaoyun) / Skill: 龙威
-- original (combo bookkeeping modelled on tenyear/pkg/tenyear_wei/skills/baguan.lua)
local U = require "packages.utility.utility"

local longwei = fk.CreateSkill {
  name = "tj104__longwei",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj104__longwei"] = "龙威",
  [":tj104__longwei"] = "连招技 （基本牌+基本牌），你选择一名其他角色，获得其区域内的一张牌，然后视为对其使用一张【决斗】，你以此法对其造成伤害后，直到你的下回合开始时，其不能使用或打出一种你声明的牌。",
  ["@@tj104__longwei"] = "龙威 +基本牌",
  ["@tj104__longwei_ban"] = "龙威 禁",
  ["#tj104__longwei-choose"] = "龙威：你可以获得一名其他角色区域内的一张牌，然后视为对其使用【决斗】",
  ["#tj104__longwei-name"] = "龙威：声明一种牌名，%dest 直到你的下回合开始时不能使用或打出此牌",
}

local combo_spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(longwei.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[longwei.name] and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isAllNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isAllNude()
      end),
      min_num = 1,
      max_num = 1,
      skill_name = longwei.name,
      prompt = "#tj104__longwei-choose",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "@@tj104__longwei", 0)
    if not to:isAllNude() then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "hej",
        skill_name = longwei.name,
      })
      if id then
        room:obtainCard(player, id, false, fk.ReasonPrey, player, longwei.name)
      end
    end
    if player.dead or to.dead then return end
    local use = room:useVirtualCard("duel", nil, player, to, longwei.name, true)
    if not use or not use.damageDealt or not use.damageDealt[to] then return end
    if player.dead or to.dead then return end
    local all_names = Fk:getAllCardNames("btde", true)
    local names = U.askForChooseCardNames(room, player, all_names, 1, 1, longwei.name,
      "#tj104__longwei-name::" .. to.id, all_names, false)
    local name = names and names[1] or "slash"
    room:addTableMarkIfNeed(to, "@tj104__longwei_ban", name)
    room:addTableMark(player, "tj104__longwei_record", { to.id, name })
  end,
}

longwei:addEffect(fk.CardUseFinished, combo_spec)
longwei:addEffect(fk.CardRespondFinished, combo_spec)

local record_spec = {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(longwei.name, true) and
      not table.contains(data.card.skillNames, longwei.name)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if data.card.type == Card.TypeBasic then
      if player:getMark("@@tj104__longwei") > 0 then
        data.extra_data = data.extra_data or {}
        data.extra_data.combo_skill = data.extra_data.combo_skill or {}
        data.extra_data.combo_skill[longwei.name] = true
        room:setPlayerMark(player, "@@tj104__longwei", 0)
      else
        room:setPlayerMark(player, "@@tj104__longwei", 1)
      end
    else
      room:setPlayerMark(player, "@@tj104__longwei", 0)
    end
  end,
}

longwei:addEffect(fk.AfterCardUseDeclared, record_spec)
longwei:addEffect(fk.PreCardRespond, record_spec)

longwei:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@tj104__longwei_ban"), card.trueName)
  end,
  prohibit_response = function(self, player, card)
    return card and table.contains(player:getTableMark("@tj104__longwei_ban"), card.trueName)
  end,
})

local function clearLongwei(player)
  local room = player.room
  for _, rec in ipairs(player:getTableMark("tj104__longwei_record")) do
    local p = room:getPlayerById(rec[1])
    if p then
      room:removeTableMark(p, "@tj104__longwei_ban", rec[2])
    end
  end
  room:setPlayerMark(player, "tj104__longwei_record", 0)
end

longwei:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj104__longwei_record") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    clearLongwei(player)
  end,
})

longwei:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj104__longwei_record") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    clearLongwei(player)
  end,
})

longwei:addLoseEffect(function(self, player)
  player.room:setPlayerMark(player, "@@tj104__longwei", 0)
end)

-- AI (batch3): prey + duel the enemy with the lowest hp (the banned card name dialog has no AI hook -> 杀).
longwei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local res = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    table.sort(res, function(a, b) return a.hp < b.hp end)
    if #res > 0 then return { res[1] }, 1 end
    return {}, 0
  end,
})

return longwei
