-- General: tj243__mouxuezong (谋薛综)  Skill: 诫训
-- adapted from mobile/pkg/yj_ex/skills/jiexun.lua

local jiexun = fk.CreateSkill {
  name = "tj243__jiexun",
}

Fk:loadTranslationTable{
  ["tj243__jiexun"] = "诫训",
  [":tj243__jiexun"] = "一名角色的回合结束时，你可以选择一种本轮未选择过的花色，令一名不为其与你的角色摸等同于场上此花色牌数的牌（至多摸五张），然后弃置X张牌（X为此技能本轮发动过的次数），你获得其中该花色的牌。",

  ["#tj243__jiexun_active"] = "诫训",
  ["#tj243__jiexun-choose"] = "诫训：选择一种花色，令一名角色摸场上该花色牌数的牌，然后其弃置%arg张牌，你获得其中该花色的牌",
  ["tj243__jiexun_num"] = "%arg（场上%arg2张）",
  ["#tj243__jiexun-discard"] = "诫训：请弃置%arg张牌（其中的%arg2牌将被 %src 获得）",
}

local suits = { "log_spade", "log_heart", "log_club", "log_diamond" }

jiexun:addAuxActiveSkill("#tj243__jiexun_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local mapper = {
      log_spade = 0,
      log_club = 0,
      log_heart = 0,
      log_diamond = 0,
    }
    for _, p in ipairs(Fk:currentRoom().alive_players) do
      for _, id in ipairs(p:getCardIds("ej")) do
        local suit = Fk:getCardById(id):getSuitString(true)
        if mapper[suit] then
          mapper[suit] = mapper[suit] + 1
        end
      end
    end
    local choices = {}
    for _, k in ipairs(suits) do
      if not table.contains(player:getTableMark("tj243__jiexun-round"), k) then
        table.insert(choices, "tj243__jiexun_num:::" .. k .. ":" .. math.min(mapper[k], 5))
      end
    end
    return UI.ComboBox { choices = choices }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select ~= Fk:currentRoom().current
  end,
})

jiexun:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiexun.name) and #player:getTableMark("tj243__jiexun-round") < 4 and
      table.find(player.room.alive_players, function(p)
        return p ~= player and p ~= target
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj243__jiexun_active",
      prompt = "#tj243__jiexun-choose:::" .. (player:usedSkillTimes(jiexun.name, Player.HistoryRound) + 1),
      cancelable = true,
    })
    if success and dat and dat.interaction and #dat.targets > 0 then
      local splited = string.split(dat.interaction, ":")
      event:setCostData(self, { tos = dat.targets, suit = splited[4], num = tonumber(splited[5]) or 0 })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    local suit_str = dat.suit
    room:addTableMarkIfNeed(player, "tj243__jiexun-round", suit_str)
    local m = player:usedSkillTimes(jiexun.name, Player.HistoryRound)
    if dat.num > 0 then
      to:drawCards(dat.num, jiexun.name)
    end
    if to:isNude() or to.dead then return end
    local throw = room:askToDiscard(to, {
      min_num = m,
      max_num = m,
      include_equip = true,
      skill_name = jiexun.name,
      prompt = "#tj243__jiexun-discard:" .. player.id .. "::" .. m .. ":" .. suit_str,
      cancelable = false,
    })
    if player.dead or #throw == 0 then return end
    local get = table.filter(throw, function(id)
      return Fk:getCardById(id):getSuitString(true) == suit_str and room:getCardArea(id) == Card.DiscardPile
    end)
    if #get > 0 then
      room:obtainCard(player, get, true, fk.ReasonJustMove, player, jiexun.name)
    end
  end,
})

-- 友方：摸 n 弃 m，n > m 才给；敌方：弃 m 摸 n，m > n 才给（且其得有牌）。取差值最大的花色+角色
jiexun:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "#tj243__jiexun_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local skill = Fk.skills["#tj243__jiexun_active"]
    local spec = skill and skill:interaction(ai.player)
    if not spec or not spec.choices then return nil end
    local m = ai.player:usedSkillTimes(self.skill_name, Player.HistoryRound) + 1
    local best, best_val = nil, 0
    for _, choice in ipairs(spec.choices) do
      local n = tonumber(choice:split(":")[5]) or 0
      for _, p in ipairs(ai.room.alive_players) do
        if p ~= ai.player and p ~= ai.room.current then
          local v = 0
          if ai:isFriend(p) then
            v = n - m
          elseif ai:isEnemy(p) and #p:getCardIds("he") + n >= m then
            v = m - n
          end
          if v > best_val then best, best_val = { {}, { p }, choice }, v end
        end
      end
    end
    return best, best_val * 50
  end,
})

return jiexun
