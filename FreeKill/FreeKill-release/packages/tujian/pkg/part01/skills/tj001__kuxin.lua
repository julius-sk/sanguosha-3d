-- General: tj001__mocaocao (魔曹操)  Skill: tj001__kuxin (枯心)
-- original
local skill = fk.CreateSkill {
  name = "tj001__kuxin",
}

Fk:loadTranslationTable{
  ["tj001__kuxin"] = "枯心",
  [":tj001__kuxin"] = "当你受到伤害后，你可以令所有其他角色依次展示任意张手牌，你选择获得所有角色展示的牌或一名其他角色未展示的所有手牌并展示之，若你没有因此获得♥牌，你弃置获得的牌并翻面。",

  ["#tj001__kuxin-show"] = "枯心：请展示任意张手牌，%src 将获得所有角色展示的牌，或一名角色未展示的所有手牌",
  ["tj001__kuxin_shown"] = "获得所有角色展示的牌",
  ["tj001__kuxin_hidden"] = "获得一名其他角色未展示的所有手牌",
  ["#tj001__kuxin-choice"] = "枯心：请选择一项（若未因此获得♥牌，你弃置获得的牌并翻面）",
  ["#tj001__kuxin-choose"] = "枯心：选择一名角色，获得其未展示的所有手牌",
}

skill:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local shown = {} ---@type table<integer, integer[]>
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if player.dead then return end
      if not p.dead and not p:isKongcheng() then
        local cards = room:askToCards(p, {
          min_num = 1,
          max_num = p:getHandcardNum(),
          include_equip = false,
          skill_name = skill.name,
          prompt = "#tj001__kuxin-show:" .. player.id,
          cancelable = true,
        })
        if #cards > 0 then
          p:showCards(cards)
          shown[p.id] = cards
        end
      end
    end
    if player.dead then return end
    -- recompute what is still in hand
    local all_shown = {}
    local hidden_targets = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      local hand = p:getCardIds("h")
      local s = table.filter(shown[p.id] or {}, function(id) return table.contains(hand, id) end)
      shown[p.id] = s
      table.insertTable(all_shown, s)
      if #hand > #s then
        table.insert(hidden_targets, p)
      end
    end
    local choices = {}
    if #all_shown > 0 then table.insert(choices, "tj001__kuxin_shown") end
    if #hidden_targets > 0 then table.insert(choices, "tj001__kuxin_hidden") end
    local got = {}
    if #choices > 0 then
      local choice = room:askToChoice(player, {
        choices = choices,
        all_choices = { "tj001__kuxin_shown", "tj001__kuxin_hidden" },
        skill_name = skill.name,
        prompt = "#tj001__kuxin-choice",
      })
      if choice == "tj001__kuxin_shown" then
        got = all_shown
        room:moveCardTo(got, Card.PlayerHand, player, fk.ReasonPrey, skill.name, nil, true, player)
      else
        local to = room:askToChoosePlayers(player, {
          targets = hidden_targets,
          min_num = 1,
          max_num = 1,
          skill_name = skill.name,
          prompt = "#tj001__kuxin-choose",
          cancelable = false,
        })[1]
        got = table.filter(to:getCardIds("h"), function(id)
          return not table.contains(shown[to.id], id)
        end)
        room:moveCardTo(got, Card.PlayerHand, player, fk.ReasonPrey, skill.name, nil, false, player)
        if player.dead then return end
        got = table.filter(got, function(id) return table.contains(player:getCardIds("h"), id) end)
        if #got > 0 then
          player:showCards(got)
        end
      end
    end
    if player.dead then return end
    if table.find(got, function(id) return Fk:getCardById(id).suit == Card.Heart end) then return end
    got = table.filter(got, function(id)
      return table.contains(player:getCardIds("h"), id) and not player:prohibitDiscard(id)
    end)
    if #got > 0 then
      room:throwCard(got, skill.name, player, player)
    end
    if not player.dead then
      player:turnOver()
    end
  end,
})

-- AI：没拿到♥牌要弃牌并翻面，所以只在背面朝上（翻回来是好事）或有敌人手牌 >= 3 张（多半有♥）时发动。
-- 选项：有敌人手牌 >= 3 张就拿其未展示的全部手牌，否则拿展示的牌。
-- 其他角色展示：魔曹操的队友展示自己最不值钱的一张♥牌（帮他避免翻面），敌人不展示。
local function kuxinBestEnemy(ai)
  local best
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
  end
  return best
end
skill:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.player.faceup then return true end
    local p = kuxinBestEnemy(ai)
    return p ~= nil and p:getHandcardNum() >= 3
  end,
})
skill:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local p = kuxinBestEnemy(ai)
    if table.contains(choices, "tj001__kuxin_hidden") and p and p:getHandcardNum() >= 3 then
      return { "tj001__kuxin_hidden" }, 1
    end
    if table.contains(choices, "tj001__kuxin_shown") then return { "tj001__kuxin_shown" }, 1 end
    return { choices[1] }, 0
  end,
})
skill:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      local better = not best or (ai:isEnemy(p) and not ai:isEnemy(best)) or
        (ai:isEnemy(p) == ai:isEnemy(best) and p:getHandcardNum() > best:getHandcardNum())
      if better then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
skill:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local from = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2] or "") or -1)
    if not (from and ai:isFriend(from)) then return {}, 0 end
    local hearts = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).suit == Card.Heart end)
    if #hearts == 0 then return {}, 0 end
    ai:sortCards(hearts, "keep_value")
    return { hearts[1] }, 1
  end,
})

return skill
