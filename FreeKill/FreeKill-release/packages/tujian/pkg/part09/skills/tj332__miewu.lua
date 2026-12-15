-- General: 界杜预 (tj332__jieduyu) / Skill: 灭吴
-- adapted from mobile/pkg/mobile_shiji/skills/miewu.lua
local miewu = fk.CreateSkill {
  name = "tj332__miewu",
}

Fk:loadTranslationTable{
  ["tj332__miewu"] = "灭吴",
  [":tj332__miewu"] = "每回合每种牌名限一次，你可以移去1个“武库”标记，将一张牌当任意一张非装备牌使用或打出，然后你摸一张牌。",

  ["#tj332__miewu"] = "灭吴：弃置1枚武库标记，将一张牌当任意基本牌或锦囊牌使用或打出，然后摸一张牌",

}

miewu:addEffect("viewas", {
  pattern = ".",
  prompt = "#tj332__miewu",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("btd")
    local used = player:getTableMark("tj332__miewu-turn")
    local ban = table.filter(all_names, function (name)
      return table.contains(used, Fk:cloneCard(name).trueName)
    end)
    local names = player:getViewAsCardNames(miewu.name, all_names, nil, ban)
    if #names == 0 then return end
    return UI.CardNameBox {choices = names, all_choices = all_names}
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcards(cards)
    card.skillName = miewu.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    room:removePlayerMark(player, "@tj332__wuku")
    room:addTableMarkIfNeed(player, "tj332__miewu-turn", use.card.trueName)
  end,
  enabled_at_play = function(self, player)
    return player:getMark("@tj332__wuku") > 0
  end,
  enabled_at_response = function(self, player, response)
    return player:getMark("@tj332__wuku") > 0
  end,
})

local miewu_spec = {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(data.card.skillNames, miewu.name) and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, miewu.name)
  end,
}

miewu:addEffect(fk.CardUseFinished, miewu_spec)
miewu:addEffect(fk.CardRespondFinished, miewu_spec)

-- AI（出牌阶段）: “武库”≥2 时（留一个应急），把最不值钱的手牌当无中生有/顺手牵羊/过河拆桥/决斗使用；
-- 响应（闪、桃、无懈等）交给引擎默认方案
local miewu_names = { "ex_nihilo", "snatch", "dismantlement", "duel" }
miewu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    if player:getMark("@tj332__wuku") < 2 then return nil end
    local hand = player:getCardIds("h")
    if #hand == 0 then return nil end
    ai:sortCards(hand, "keep_value")
    local id = hand[1]
    local used = player:getTableMark("tj332__miewu-turn")
    local best, best_val = nil, 60
    for _, name in ipairs(miewu_names) do
      local card = Fk.all_card_types[name] and Fk:cloneCard(name, nil, nil, miewu.name, { id })
      if card and not table.contains(used, card.trueName) and player:canUse(card) and not player:prohibitUse(card) then
        if name == "ex_nihilo" then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = { player }, card = card }
          end)
          if v > best_val then best, best_val = { { id }, {}, name }, v end
        else
          for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
            if ai:isEnemy(p) and player:canUseTo(card, p) then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = { p }, card = card }
              end)
              if v > best_val then best, best_val = { { id }, { p }, name }, v end
            end
          end
        end
      end
    end
    return best, best_val
  end,
})

return miewu
