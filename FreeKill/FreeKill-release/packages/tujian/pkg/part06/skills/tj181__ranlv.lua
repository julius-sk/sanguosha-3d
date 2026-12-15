-- General: tj181__cuizhi (崔芷)  Skill: tj181__ranlv (燃缕)
-- adapted from tenyear/tenyear_huicui/skills/ranlv.lua
local ranlv = fk.CreateSkill {
  name = "tj181__ranlv",
  dynamic_desc = function (self, player)
    if #player:getTableMark(self.name) == 3 then
      return "dummyskill"
    else
      local choices = {}
      for i = 1, 3, 1 do
        if not table.contains(player:getTableMark(self.name), "tj181__ranlv"..i) then
          table.insert(choices, Fk:translate("tj181__ranlv"..i))
        else
          table.insert(choices, "<font color=\'gray\'>"..Fk:translate("tj181__ranlv"..i).."</font>")
        end
      end
      return "tj181__ranlv_inner:"..table.concat(choices, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["tj181__ranlv"] = "燃缕",
  [":tj181__ranlv"] = "有角色受到非属性伤害后，你可选择一项执行并移除：1.横置或重置至多四名角色；2.摸三张牌；3.弃置一名角色两张牌。",

  [":tj181__ranlv_inner"] = "有角色受到非属性伤害后，你可以选择一项执行并移除：{1}。",

  ["#tj181__ranlv-invoke"] = "燃缕：你可以选择一项执行并移除",
  ["ranlv1"] = "横置或重置至多四名角色",
  ["ranlv2"] = "摸三张牌",
  ["ranlv3"] = "弃置一名角色两张牌",
  ["#ranlv1-choose"] = "燃缕：横置或重置至多四名角色",
  ["#ranlv3-choose"] = "燃缕：弃置一名角色两张牌",

}

ranlv:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(ranlv.name) and
      --data.card and data.card.color ~= Card.Black and
      data.damageType == fk.NormalDamage and
      #player:getTableMark(ranlv.name) < 3
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local all_choices = { "ranlv1", "ranlv2", "ranlv3" }
    local choices = table.filter(all_choices, function (choice)
      return not table.contains(player:getTableMark(ranlv.name), choice)
    end)
    -- fix 2026-12-14：没有可弃牌的角色时不提供选项3（原来会弹一个 pattern "false" 的空询问）
    local targets3 = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    if table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      table.insert(targets3, player)
    end
    if #targets3 == 0 then
      table.removeOne(choices, "ranlv3")
    end
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      skill_name = ranlv.name,
      prompt = "#tj181__ranlv-invoke",
      choices = choices,
      all_choices = all_choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      if choice == "ranlv1" then
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 4,
          targets = room.alive_players,
          skill_name = ranlv.name,
          prompt = "#ranlv1-choose",
          cancelable = true,
        })
        if #tos > 0 then
          room:sortByAction(tos)
          event:setCostData(self, { tos = tos, choice = choice })
          return true
        end
      elseif choice == "ranlv2" then
        event:setCostData(self, { choice = choice })
        return true
      elseif choice == "ranlv3" then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets3,
          skill_name = ranlv.name,
          prompt = "#ranlv3-choose",
          cancelable = true,
        })
        if #to > 0 then
          event:setCostData(self, { tos = to, choice = choice })
          return true
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMark(player, ranlv.name, choice)
    if choice == "ranlv1" then
      local tos = event:getCostData(self).tos or {}
      for _, p in ipairs(tos) do
        if not p.dead then
          p:setChainState(not p.chained)
        end
      end
    elseif choice == "ranlv2" then
      player:drawCards(3, ranlv.name)
    elseif choice == "ranlv3" then
      local to = event:getCostData(self).tos[1]
      local cards = {}
      if to == player then
        cards = room:askToDiscard(player, {
          min_num = 1,
          max_num = 2,
          include_equip = true,
          skill_name = ranlv.name,
          cancelable = false,
          skip = true,
        })
      else
        cards = room:askToChooseCards(player, {
          min = 1,
          max = 2,
          target = to,
          flag = "he",
          skill_name = ranlv.name,
        })
      end
      room:throwCard(cards, ranlv.name, to, player)
    end
  end,
})

ranlv:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, ranlv.name, 0)
end)

-- AI (batch3): draw 3 first; else discard an enemy's 2 cards; else chain enemies / unchain friends (>= 2 of them).
ranlv:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "ranlv2") then return { "ranlv2" }, 1 end
    if table.contains(choices, "ranlv3") and table.find(ai.room:getOtherPlayers(ai.player, false), function(p)
      return ai:isEnemy(p) and #p:getCardIds("he") >= 2
    end) then
      return { "ranlv3" }, 1
    end
    if table.contains(choices, "ranlv1") and #table.filter(ai.room.alive_players, function(p)
      return (ai:isEnemy(p) and not p.chained) or (ai:isFriend(p) and p.chained)
    end) >= 2 then
      return { "ranlv1" }, 1
    end
    if table.contains(choices, "Cancel") then return { "Cancel" }, 0 end
    return { choices[1] }, 0
  end,
})
ranlv:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ts = ai:getEnabledTargets()
    if ai.data[2] == "#ranlv1-choose" then
      local res = table.filter(ts, function(p)
        return (ai:isEnemy(p) and not p.chained) or (ai:isFriend(p) and p.chained)
      end)
      return table.slice(res, 1, 5), 1
    end
    local best, n = nil, 0
    for _, p in ipairs(ts) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return ranlv
