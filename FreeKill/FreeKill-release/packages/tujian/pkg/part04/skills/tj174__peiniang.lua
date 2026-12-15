-- General: 庞凤衣 (tj174__pangfengyi)
-- Skill: 醅酿 (tj174__peiniang)
-- adapted from tenyear/pkg/tenyear_sp/skills/peiniang.lua

local peiniang = fk.CreateSkill{
  name = "tj174__peiniang",
}

Fk:loadTranslationTable{
  ["tj174__peiniang"] = "醅酿",
  [":tj174__peiniang"] = "你可以将一张“异瞳”选择花色的牌当无次数限制的【酒】使用。当一名角色进入濒死状态时，你可以对其使用一张【酒】( 效果改为令其将体力值回复至1点）。",

  ["#tj174__peiniang"] = "醅酿：你可以将一张%arg牌当【酒】使用（无次数限制）",
  ["#tj174__peiniang-use"] = "醅酿：你可以对 %dest 使用【酒】（或将“异瞳”花色的牌当【酒】），令其将体力回复至1点",
}

local yitong_mark = "@tj174__yitong"

peiniang:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "analeptic",
  prompt = function(self, player)
    return "#tj174__peiniang:::"..player:getMark(yitong_mark)
  end,
  handly_pile = true,
  filter_pattern = function(self, player, card_name, selected)
    if type(player:getMark(yitong_mark)) == "string" then
      return {
        min_num = 1,
        max_num = 1,
        pattern = ".|.|"..string.sub(player:getMark(yitong_mark), 5),
      }
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local card = Fk:cloneCard("analeptic")
    card.skillName = peiniang.name
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function(self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return player:getMark(yitong_mark) ~= 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and player:getMark(yitong_mark) ~= 0
  end,
})

peiniang:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and table.contains(card.skillNames, peiniang.name)
  end,
})

peiniang:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(peiniang.name) and not target.dead and
      #player:getHandlyIds() + #player:getCardIds("e") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(table.connect(player:getHandlyIds(), player:getCardIds("e")), function(id)
      local analeptic = Fk:getCardById(id)
      if analeptic.name == "analeptic" then
        return not player:prohibitUse(analeptic) and not player:isProhibited(target, analeptic)
      elseif analeptic:getSuitString(true) == player:getMark(yitong_mark) then
        analeptic = Fk:cloneCard("analeptic")
        analeptic.skillName = peiniang.name
        analeptic:addSubcard(id)
        return not player:prohibitUse(analeptic) and not player:isProhibited(target, analeptic)
      end
    end)
    if #ids == 0 then return end
    local card = room:askToCards(player, {
      skill_name = peiniang.name,
      include_equip = true,
      min_num = 1,
      max_num = 1,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj174__peiniang-use::"..target.id,
      cancelable = true,
      expand_pile = player:getHandlyIds(false),
    })
    if #card > 0 then
      event:setCostData(self, { cards = card, tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    local card
    if Fk:getCardById(id).name == "analeptic" then
      card = Fk:getCardById(id)
    else
      card = Fk:cloneCard("analeptic")
      card.skillName = peiniang.name
      card:addSubcard(id)
    end
    room:useCard{
      from = player,
      tos = { target },
      extra_data = {
        analepticRecover = true,
        tj174__peiniang = true,
      },
      card = card,
      extraUse = true,
    }
  end,
})

-- effect changed to "recover hp up to 1"
peiniang:addEffect(fk.PreHpRecover, {
  can_refresh = function(self, event, target, player, data)
    if target == player and data.card and data.card.trueName == "analeptic" and player.hp < 0 then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return e and e.data.extra_data and e.data.extra_data.tj174__peiniang
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.num = math.max(data.num, 1 - player.hp)
  end,
})

-- AI 1：出牌阶段，手里有【杀】且能杀到敌人、还没喝酒时，把一张不重要的“异瞳”花色牌当【酒】喝
peiniang:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if ai.command ~= "PlayCard" or player.drank > 0 then return end
    local slashes = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    if #slashes == 0 or not player:canUse(Fk:getCardById(slashes[1])) then return end
    local target_val = 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isEnemy(p) and player:canUseTo(Fk:getCardById(slashes[1]), p) then
        target_val = math.max(target_val, ai:getBenefitOfEvents(function(logic)
          logic:damage { from = player, to = p, damage = 1, skillName = self.skill_name }
        end))
      end
    end
    if target_val <= 0 then return end
    -- 不拿唯一的【杀】、【桃】、真【酒】来转化
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local name = Fk:getCardById(id).trueName
      return (name ~= "slash" or #slashes > 1) and name ~= "peach" and name ~= "analeptic"
    end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, {} }, target_val + 10
  end,
})

-- AI 2：有角色濒死时，若是队友（含自己）就用【酒】救
peiniang:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local id = tonumber(ai.data[2]:split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return peiniang
