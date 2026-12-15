-- 伏完 (tj306__fuwan) / 谋溃 (tj306__moukui)
-- adapted from tenyear/pkg/tenyear_huicui/skills/moukui.lua and sp/pkg/sp/skills/moukui.lua (FreeKill community packages, GPL-3.0)

local tj306__moukui = fk.CreateSkill {
  name = "tj306__moukui",
  dynamic_desc = function(self, player)
    local x, y = player:getMark("tj306__moukui_draw"), player:getMark("tj306__moukui_discard")
    if x > 0 or y > 0 then
      return "tj306__moukui_inner:" .. (1 + x) .. ":" .. (1 + y)
    end
  end,
}

Fk:loadTranslationTable {
  ["tj306__moukui"] = "谋溃",
  [":tj306__moukui"] = "当你使用【杀】指定目标时，你可选择一项：1.摸一张牌；2.弃置目标一张牌。背水：此【杀】被抵消后你弃置一张牌。",
  [":tj306__moukui_inner"] = "当你使用【杀】指定目标时，你可选择一项：1.摸{1}张牌；2.弃置目标{2}张牌。背水：此【杀】被抵消后你弃置一张牌。",

  ["tj306__moukui_draw"] = "摸%arg张牌",
  ["tj306__moukui_discard"] = "弃置目标%arg张牌",
  ["tj306__moukui_beishui"] = "背水：此【杀】被抵消后你弃置一张牌",
  ["#tj306__moukui-invoke"] = "谋溃：你可以选择一项",
  ["#tj306__moukui-choose"] = "谋溃：弃置一名目标角色%arg张牌",
  ["#tj306__moukui-discard"] = "谋溃：此【杀】被抵消，你需弃置一张牌",
}

tj306__moukui:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj306__moukui.name) and
      data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = 1 + player:getMark("tj306__moukui_draw")
    local y = 1 + player:getMark("tj306__moukui_discard")
    local draw, discard = "tj306__moukui_draw:::" .. x, "tj306__moukui_discard:::" .. y
    local all_choices = { draw, discard, "tj306__moukui_beishui", "Cancel" }
    local choices = { draw }
    local targets = table.filter(data.use.tos, function(p)
      return not p:isNude() and not p.dead
    end)
    if #targets > 0 then
      table.insert(choices, discard)
    end
    table.insert(choices, "tj306__moukui_beishui")
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = tj306__moukui.name,
      prompt = "#tj306__moukui-invoke",
    })
    if choice == "Cancel" then return false end
    local do_draw = choice == draw or choice == "tj306__moukui_beishui"
    local do_discard = (choice == discard or choice == "tj306__moukui_beishui") and #targets > 0
    local tos
    if do_discard then
      tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = tj306__moukui.name,
        prompt = "#tj306__moukui-choose:::" .. y,
        cancelable = false,
      })
      if #tos == 0 then tos = { targets[1] } end
    end
    event:setCostData(self, {
      tos = tos,
      draw = do_draw and x or 0,
      discard = do_discard and y or 0,
      beishui = choice == "tj306__moukui_beishui",
    })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    if dat.beishui then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj306__moukui = data.extra_data.tj306__moukui or {}
      table.insertIfNeed(data.extra_data.tj306__moukui, player.id)
    end
    if dat.draw > 0 then
      player:drawCards(dat.draw, tj306__moukui.name)
      if player.dead then return end
    end
    if dat.discard > 0 and dat.tos then
      local to = dat.tos[1]
      if not to.dead and not to:isNude() then
        local ids = room:askToChooseCards(player, {
          target = to,
          min = math.min(dat.discard, #to:getCardIds("he")),
          max = dat.discard,
          flag = "he",
          skill_name = tj306__moukui.name,
        })
        room:throwCard(ids, tj306__moukui.name, to, player)
      end
    end
  end,
})

-- beishui: after this slash is offset, you discard one card
tj306__moukui:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.from == player and data.card.trueName == "slash" and not player.dead and not player:isNude() then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
      if e then
        local use = e.data
        return use.extra_data and use.extra_data.tj306__moukui and
          table.contains(use.extra_data.tj306__moukui, player.id)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tj306__moukui.name,
      prompt = "#tj306__moukui-discard",
      cancelable = false,
    })
  end,
})

-- AI: vs an enemy with cards take 背水 (draw + discard) unless low on cards; otherwise just draw
tj306__moukui:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local draw, discard, beishui
    for _, c in ipairs(choices) do
      if c:startsWith("tj306__moukui_draw") then draw = c
      elseif c:startsWith("tj306__moukui_discard") then discard = c
      elseif c == "tj306__moukui_beishui" then beishui = c end
    end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local tos = e and e.data.tos or {}
    local enemy = table.find(tos, function(p) return ai:isEnemy(p) and not p:isNude() end)
    if discard and enemy then
      if beishui and #ai.player:getCardIds("he") >= 2 then return { beishui }, 1 end
      return { discard }, 1
    end
    return { draw or choices[1] }, 1
  end,
})

tj306__moukui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    best = best or ai:getEnabledTargets()[1]
    return best and { best } or {}, 1
  end,
})

-- discarding y cards: equipment first, then hand
tj306__moukui:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    local ids = {}
    for _, area in ipairs({ "$Equip", "$Hand" }) do
      for _, pile in ipairs(ai.data.data) do
        if pile[1] == area then
          for _, id in ipairs(pile[2]) do
            if #ids < (ex.max or 1) then table.insert(ids, id) end
          end
        end
      end
    end
    return ids, 1
  end,
})

return tj306__moukui
