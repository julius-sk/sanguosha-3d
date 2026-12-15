
local jieying = fk.CreateSkill {
  name = "ofl__jieyingg",
}

Fk:loadTranslationTable{
  ["ofl__jieyingg"] = "劫营",
  [":ofl__jieyingg"] = "游戏开始时，你获得两枚“营”；回合结束时，你可以移动“营”。"..
  "有“营”的角色摸牌阶段多摸一张牌、出牌阶段使用【杀】的次数上限+1、弃牌阶段手牌上限+1。"..
  "其他角色的回合结束时，若其有“营”，你获得其所有手牌和“营”。",

  ["@ofl__jieyingg_camp"] = "营",

  ["$ofl__jieyingg1"] = "夜借太阴力，百骑化鬼雄！",
  ["$ofl__jieyingg2"] = "弓铃惊鸦羽，血染夜幕红！",
}

jieying:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@ofl__jieyingg_camp", 2)
  end,
})

jieying:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and target:getMark("@ofl__jieyingg_camp") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

jieying:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(jieying.name) and target:getMark("@ofl__jieyingg_camp") > 0 then
      if target == player then
        return #player.room:getOtherPlayers(player, false) > 0
      else
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if target == player then
      local room = player.room
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = jieying.name,
        prompt = "#jieyingg-choose",
        cancelable = true,
      })
      if #to > 0 then
        event:setCostData(self, { tos = to })
        return true
      end
    else
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      local to = event:getCostData(self).tos[1]
      room:removePlayerMark(player, "@ofl__jieyingg_camp", 1)
      room:addPlayerMark(to, "@ofl__jieyingg_camp", 1)
      while player:getMark("@ofl__jieyingg_camp") > 0 do
        to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room:getOtherPlayers(player, false),
          skill_name = jieying.name,
          prompt = "#jieyingg-choose",
          cancelable = true,
        })
        if #to > 0 then
          to = to[1]
          room:removePlayerMark(player, "@ofl__jieyingg_camp", 1)
          room:addPlayerMark(to, "@ofl__jieyingg_camp", 1)
        else
          return
        end
      end
    else
      local n = target:getMark("@ofl__jieyingg_camp")
      room:setPlayerMark(target, "@ofl__jieyingg_camp", 0)
      room:addPlayerMark(player, "@ofl__jieyingg_camp", n)
      if not target:isKongcheng() then
        room:obtainCard(player, target:getCardIds("h"), false, fk.ReasonPrey, player, jieying.name)
      end
    end
  end,
})

jieying:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card)
    if card and card.trueName == "slash" and
      player:getMark("@ofl__jieyingg_camp") > 0 then
      return #table.filter(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(jieying.name)
      end)
    end
  end,
})

jieying:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:getMark("@ofl__jieyingg_camp") > 0 and player.phase == Player.Discard then
      return #table.filter(Fk:currentRoom().alive_players, function (p)
        return p:hasSkill(jieying.name)
      end)
    end
  end,
})

jieying:addLoseEffect(function (self, player)
  local room = player.room
  if table.every(room.alive_players, function (p)
    return not p:hasSkill(jieying.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      room:setPlayerMark(p, "@ofl__jieyingg_camp", 0)
    end
  end
end)

return jieying
