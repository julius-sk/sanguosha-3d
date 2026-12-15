-- General: tj208__mouzhugejin (谋诸葛瑾)  Skill: 弘援
-- adapted from mobile/pkg/mobile_mougong/skills/hongyuan.lua (FreeKill community package, GPL-3.0)

local hongyuan = fk.CreateSkill({
  name = "tj208__hongyuan",
  tags = { Skill.Charge },
})

Fk:loadTranslationTable{
  ["tj208__hongyuan"] = "弘援",
  [":tj208__hongyuan"] = "蓄力技（1/4），当你一次获得至少两张牌后，你可以减少1点蓄力点，令至多两名角色各摸一张牌；当一名其他角色一次性失去至少两张牌后，你可以减少1点蓄力点，令其摸两张牌。",

  ["#tj208__hongyuan-choose"] = "弘援：你可以消耗1点蓄力点，令至多两名角色各摸一张牌",
  ["#tj208__hongyuan-invoke"] = "弘援：你可以消耗1点蓄力点，令 %src 摸%arg张牌",

}

local U = require "packages.utility.utility"

hongyuan:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(hongyuan.name) or player:getMark("skill_charge") == 0 then return false end
    local plist = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand then
        if #move.moveInfo > 1 then
          table.insert(plist, player)
        end
      end
      if move.from and move.from ~= player and move.from:isAlive() then
        if #table.filter(move.moveInfo, function (info)
          return info.fromArea == Player.Hand or info.fromArea == Player.Equip
        end) > 1 then
          table.insert(plist, move.from)
        end
      end
    end
    if #plist > 0 then
      event:setCostData(self, { tos = plist })
      return true
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local plist = table.simpleClone(event:getCostData(self).tos)
    player.room:sortByAction(plist)
    for _, p in ipairs(plist) do
      if not player:hasSkill(hongyuan.name) or player:getMark("skill_charge") == 0 then break end
      if p:isAlive() then
        self:doCost(event, p, player, data)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if target == player then
      local tos = room:askToChoosePlayers(
        player,
        {
          targets = room:getAlivePlayers(false),
          min_num = 1,
          max_num = 2,
          prompt = "#tj208__hongyuan-choose",
          skill_name = hongyuan.name
        }
      )
      if #tos > 0 then
        room:sortByAction(tos)
        event:setCostData(self, { tos = tos })
        return true
      end
    elseif
      room:askToSkillInvoke(
        player,
        {
          skill_name = hongyuan.name,
          prompt = "#tj208__hongyuan-invoke:" .. target.id .. "::" .. 2
        }
      )
    then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = hongyuan.name
    local room = player.room
    U.skillCharged(player, -1)
    if target == player then
      for _, p in ipairs(event:getCostData(self).tos) do
        if not p.dead then
          p:drawCards(1, skillName)
        end
      end
    else
      target:drawCards(2, skillName)
    end
  end,
})

-- AI：自己得牌后令至多两名友方（含自己）各摸一张，手牌少的优先；其他角色失去两张以上牌后只帮队友摸两张。
hongyuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local friends = table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    table.sort(friends, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    local ret = table.slice(friends, 1, math.min(#friends, ai.data[4].num or 2) + 1)
    return ret, #ret
  end,
})
hongyuan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local parts = ai.data[2]:split(":")  -- "#tj208__hongyuan-invoke:<id>::2"
    local to = ai.room:getPlayerById(tonumber(parts[2]))
    return to ~= nil and ai:isFriend(to)
  end,
})

hongyuan:addAcquireEffect(function (self, player)
  U.skillCharged(player, 1, 4)
end)

hongyuan:addLoseEffect(function (self, player)
  U.skillCharged(player, -1, -4)
end)

return hongyuan
