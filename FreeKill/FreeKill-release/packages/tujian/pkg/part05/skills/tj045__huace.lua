-- 刘晔 (tj045__liuye) / 画策 (tj045__huace)
-- original (uses utility's #ThisTurnDiscardedRecorder; interaction modelled on tenyear/pkg/tenyear_huicui/skills/huace.lua, GPL-3.0)

local tj045__huace = fk.CreateSkill {
  name = "tj045__huace",
  add_skills = { "#ThisTurnDiscardedRecorder" },
}

Fk:loadTranslationTable{
  ["tj045__huace"] = "画策",
  [":tj045__huace"] = "出牌阶段限一次，你可以将本回合进入弃牌堆的一张黑色牌当作任意普通锦囊牌使用，然后可以将本回合进入弃牌堆的一张红色牌当作任意基本牌使用。",

  ["#tj045__huace"] = "画策：将本回合进入弃牌堆的一张黑色牌当任意普通锦囊牌使用",
  ["#tj045__huace-basic"] = "画策：你可以将本回合进入弃牌堆的一张红色牌当任意基本牌使用",
}

-- ids of cards that entered the discard pile this turn and are still there
local function discardedThisTurn(room, color)
  return table.filter(room:getBanner("ThisTurnDiscarded-turn") or {}, function(id)
    return room:getCardArea(id) == Card.DiscardPile and Fk:getCardById(id).color == color
  end)
end

tj045__huace:addEffect("viewas", {
  anim_type = "special",
  prompt = "#tj045__huace",
  expand_pile = function(self, player)
    return discardedThisTurn(Fk:currentRoom(), Card.Black)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(discardedThisTurn(Fk:currentRoom(), Card.Black), to_select)
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = Fk:getAllCardNames("t")
    local names = player:getViewAsCardNames(tj045__huace.name, all_names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj045__huace.name, cards)
  end,
  after_use = function(self, player, use)
    local room = player.room
    if player.dead then return end
    local reds = discardedThisTurn(room, Card.Red)
    if #reds == 0 then return end
    room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("b"),
      skill_name = tj045__huace.name,
      prompt = "#tj045__huace-basic",
      cancelable = true,
      card_filter = {
        n = 1,
        cards = reds,
      },
    })
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(tj045__huace.name, Player.HistoryPhase) == 0 and
      #discardedThisTurn(Fk:currentRoom(), Card.Black) > 0
  end,
  enabled_at_response = Util.FalseFunc,
})

-- AI：子牌来自弃牌堆（不花自己的牌），手算每个牌名 × 单个目标的收益（先选牌后定牌名，不走面板）
local function bestUse(ai, ids, names)
  local player = ai.player
  local best, best_val = nil, 0
  for _, id in ipairs(ids) do
    for _, name in ipairs(names) do
      local card = Fk.all_card_types[name] and Fk:cloneCard(name, nil, nil, tj045__huace.name, { id })
      if card and player:canUse(card) then
        if card.skill:getMinTargetNum(player) == 0 then
          local tos = card:getDefaultTarget(player)
          if #tos > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = tos, card = card }
            end)
            if v > best_val then best, best_val = { { id }, {}, name }, v end
          end
        elseif card.skill:getMinTargetNum(player) == 1 then
          for _, p in ipairs(ai.room.alive_players) do
            if player:canUseTo(card, p) then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = { p }, card = card }
              end)
              if v > best_val then best, best_val = { { id }, { p }, name }, v end
            end
          end
        end
      end
    end
    break -- 弃牌堆里的同色牌对结果影响不大，只试一张
  end
  return best, best_val
end

tj045__huace:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "virtual_viewas" then
      return bestUse(ai, discardedThisTurn(ai.room, Card.Red), { "peach", "slash", "fire__slash", "thunder__slash", "analeptic" })
    end
    if ai.command ~= "PlayCard" then return nil end
    return bestUse(ai, discardedThisTurn(ai.room, Card.Black), Fk:getAllCardNames("t"))
  end,
})

return tj045__huace
