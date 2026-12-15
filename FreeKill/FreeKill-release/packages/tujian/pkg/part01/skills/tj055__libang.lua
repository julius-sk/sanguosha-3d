-- General: tj055__mengda (孟达)  Skill: tj055__libang (利傍)
-- adapted from tenyear/pkg/tenyear_huicui/skills/libang.lua (GPL-3.0)
local tj055__libang = fk.CreateSkill {
  name = "tj055__libang",
}

Fk:loadTranslationTable{
  ["tj055__libang"] = "利傍",
  [":tj055__libang"] = "出牌阶段限一次，你可以弃置一张牌，获得两名其他角色各一张牌并展示，然后你进行一次判定，若这些牌的颜色与判定结果：均不同，你交给其中一名角色两张牌或失去1点体力；至少一张相同，你获得判定牌并视为对其中一名角色使用一张【杀】。",

  ["#tj055__libang"] = "利傍：弃置一张牌，获得两名其他角色各一张牌，然后判定",
  ["#tj055__libang-give"] = "利傍：交给其中一名角色两张牌，否则失去1点体力",
  ["#tj055__libang-slash"] = "利傍：视为对其中一名角色使用一张【杀】",

}

tj055__libang:addEffect("active", {
  anim_type = "control",
  prompt = "#tj055__libang",
  card_num = 1,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(tj055__libang.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected < 2 and to_select ~= player and not to_select:isNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:sortByAction(effect.tos)
    room:throwCard(effect.cards, tj055__libang.name, player, player)
    local colors = {}
    local cards = {}
    for _, p in ipairs(effect.tos) do
      if player.dead then return end
      if not p.dead and not p:isNude() then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "he",
          skill_name = tj055__libang.name,
        })
        table.insertIfNeed(cards, id)
        local color = Fk:getCardById(id):getColorString()
        if color ~= "nocolor" and color ~= "unknown" then
          table.insertIfNeed(colors, color)
        end
        room:obtainCard(player, id, true, fk.ReasonPrey, player, tj055__libang.name)
      end
    end
    if player.dead then return end
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id)
    end)
    if #cards > 0 then
      player:showCards(cards)
      if player.dead then return end
    end
    local pattern = "."
    if #colors > 0 then
      pattern = ".|.|" .. table.concat(colors, ",")
    end
    local judge = {
      who = player,
      reason = tj055__libang.name,
      pattern = {
        [".|.|nocolor"] = "bad",
        [pattern] = "same",
        [".|.|^nocolor"] = "good",
      },
    }
    room:judge(judge) ---@cast judge JudgeData
    if player.dead then return end
    if judge:matchPattern() then
      if table.contains(judge.results, "same") then
        if room:getCardArea(judge.card) == Card.DiscardPile then
          room:obtainCard(player, judge.card, true, fk.ReasonJustMove, player, tj055__libang.name)
          if player.dead then return end
        end
        local targets = table.filter(effect.tos, function(p)
          return not p.dead and not player:isProhibited(p, Fk:cloneCard("slash"))
        end)
        if #targets == 0 then return end
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj055__libang-slash",
          skill_name = tj055__libang.name,
          cancelable = false,
        })[1]
        room:useVirtualCard("slash", nil, player, to, tj055__libang.name, true)
      else
        local targets = table.filter(effect.tos, function(p)
          return not p.dead
        end)
        if #targets == 0 or #player:getCardIds("he") < 2 then
          room:loseHp(player, 1, tj055__libang.name)
        else
          local to, ids = room:askToChooseCardsAndPlayers(player, {
            min_card_num = 2,
            max_card_num = 2,
            min_num = 1,
            max_num = 1,
            targets = targets,
            skill_name = tj055__libang.name,
            prompt = "#tj055__libang-give",
            cancelable = true,
          })
          if #to > 0 and #ids > 0 then
            room:obtainCard(to[1], ids, false, fk.ReasonGive, player, tj055__libang.name)
          else
            room:loseHp(player, 1, tj055__libang.name)
          end
        end
      end
    end
  end,
})

-- AI：弃最不值钱的一张牌，从两名有牌的敌人处各拿一张（敌人不足两名就不用；体力 1 时不冒失去体力的险）。
-- 判定后：视为【杀】打收益最高的那个；要「交两张牌或失去体力」时，有队友就交给队友，否则体力 ≤ 2 才交给敌人。
tj055__libang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if player.hp < 2 then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local enemies = table.filter(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and not p:isNude()
    end)
    if #enemies < 2 then return nil end
    table.sort(enemies, function(a, b) return #a:getCardIds("he") > #b:getCardIds("he") end)
    return { { cards[1] }, { enemies[1], enemies[2] } }, 60
  end,
})

tj055__libang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local slash = Fk:cloneCard("slash")
    local best, best_val = targets[1], -99999
    for _, p in ipairs(targets) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = { p }, card = slash }
      end)
      if v > best_val then best, best_val = p, v end
    end
    return { best }, 1
  end,
})

local function libangGive(ai)
  if ai.mem.tj055_libang ~= nil then return ai.mem.tj055_libang end
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  local plan = false
  if #cards >= 2 then
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then to = p break end
    end
    if not to and ai.player.hp <= 2 then to = ai:getEnabledTargets()[1] end
    if to then plan = { to, { cards[1], cards[2] } } end
  end
  ai.mem.tj055_libang = plan
  return plan
end
tj055__libang:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = libangGive(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = libangGive(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj055__libang
