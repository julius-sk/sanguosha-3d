-- General: 界刘禅 (tj112__jieliuchan) / Skill: 激将
-- adapted from ol/pkg/ol_ex/skills/jijiang.lua (GPL-3.0)
-- 判断：「你的回合外」指刘禅的回合外（官方是代出者的回合外）。
local jijiang = fk.CreateSkill {
  name = "tj112__jijiang",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable {
  ["tj112__jijiang"] = "激将",
  [":tj112__jijiang"] = "主公技，其他蜀势力角色可以在你需要时，代替你使用或打出【杀】，若以此法出杀，则你与其各摸一张牌。你的回合外，当其他蜀势力角色使用或打出【杀】时，其可令你摸一张牌，每回合限一张。",

  ["#tj112__jijiang"] = "激将：令其他蜀势力角色选择是否替你出【杀】",
  ["#tj112__jijiang-invoke"] = "激将：是否令 %src 摸一张牌？",
}

jijiang:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#tj112__jijiang",
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = jijiang.name
    return c
  end,
  before_use = function(self, player, use)
    local room = player.room
    if #use.tos > 0 and not use.noIndicate then
      room:doIndicate(player, use.tos)
    end

    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p.kingdom == "shu" then
        local respond = room:askToResponse(p, {
          skill_name = jijiang.name,
          pattern = "slash",
          prompt = "#jijiang-ask:"..player.id,
          cancelable = true,
        })
        if respond then
          respond.skipDrop = true
          room:responseCard(respond)
          if not respond.nullified then
            use.card = respond.card
            -- 以此法出【杀】：你与其各摸一张牌
            room:addTableMark(player, "tj112__jijiang_draw", p.id)
            return
          else
            room:moveCards({
              ids = room:getSubcardsByRule(respond.card, { Card.Processing }),
              toArea = Card.DiscardPile,
              moveReason = fk.ReasonResponse,
            })
          end
        end
      end
    end

    room:setPlayerMark(player, "jijiang_failed-phase", 1)
    return jijiang.name
  end,
  enabled_at_play = function(self, player)
    return player:getMark("jijiang_failed-phase") == 0 and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p.kingdom == "shu" and p ~= player
      end)
  end,
  enabled_at_response = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p.kingdom == "shu" and p ~= player
    end)
  end,
})

local spec = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jijiang.name) and data.card.trueName == "slash" and
      target ~= player and target.kingdom == "shu" and not target.dead and player.room.current ~= player and
      player:usedEffectTimes("#tj112__jijiang_2_trig", Player.HistoryTurn) +
      player:usedEffectTimes("#tj112__jijiang_3_trig", Player.HistoryTurn) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(target, {
      skill_name = jijiang.name,
      prompt = "#tj112__jijiang-invoke:"..player.id,
    }) then
      room:doIndicate(target, {player})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jijiang.name)
  end,
}

jijiang:addEffect(fk.CardUsing, spec)
jijiang:addEffect(fk.CardResponding, spec)

-- 代出的【杀】结算后（使用或打出），你与代出者各摸一张牌
local function drawBoth(player)
  local room = player.room
  local ids = player:getTableMark("tj112__jijiang_draw")
  room:setPlayerMark(player, "tj112__jijiang_draw", 0)
  for _, pid in ipairs(ids) do
    local p = room:getPlayerById(pid)
    if not player.dead then player:drawCards(1, jijiang.name) end
    if p and not p.dead then p:drawCards(1, jijiang.name) end
  end
end
jijiang:addEffect(fk.CardUseFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj112__jijiang_draw") > 0
  end,
  on_refresh = function(self, event, target, player, data) drawBoth(player) end,
})
jijiang:addEffect(fk.CardRespondFinished, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj112__jijiang_draw") > 0
  end,
  on_refresh = function(self, event, target, player, data) drawBoth(player) end,
})

return jijiang