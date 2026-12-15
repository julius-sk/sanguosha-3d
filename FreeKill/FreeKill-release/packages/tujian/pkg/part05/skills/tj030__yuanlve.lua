-- 郭淮 (tj030__guohuai) / 远略 (tj030__yuanlve)
-- original (uses utility's premeditate helper)

local tj030__yuanlve = fk.CreateSkill {
  name = "tj030__yuanlve",
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["tj030__yuanlve"] = "远略",
  [":tj030__yuanlve"] = "出牌阶段限一次或当你受到伤害后，你可以分别观看牌堆顶和牌堆底的X张牌并用其中各一张牌蓄谋。当你成为牌的目标时，若你的蓄谋牌数大于等于X，你可以弃置一张蓄谋牌然后取消之（X为你的体力上限）",

  ["#tj030__yuanlve"] = "远略：观看牌堆顶和牌堆底各X张牌，用其中各一张牌蓄谋（X为你的体力上限）",
  ["#tj030__yuanlve-top"] = "远略：选择牌堆顶的一张牌蓄谋",
  ["#tj030__yuanlve-bottom"] = "远略：选择牌堆底的一张牌蓄谋",
  ["#tj030__yuanlve-cancel"] = "远略：你可以弃置一张蓄谋牌，取消%arg对你的目标",
  ["tj030__yuanlve_top"] = "牌堆顶",
  ["tj030__yuanlve_bottom"] = "牌堆底",
  ["tj030__yuanlve_premeditate"] = "蓄谋牌",
}

local function premeditateCards(player)
  return table.filter(player:getCardIds("j"), function(id)
    local card = player:getVirtualEquip(id)
    return card and card.name == "premeditate"
  end)
end

---@param room Room
---@param player ServerPlayer
local function doYuanlve(room, player)
  local x = player.maxHp
  if x < 1 then return end
  for _, from in ipairs({ "top", "bottom" }) do
    if player.dead or player:isJudgeAreaSealed() then return end
    local n = math.min(x, #room.draw_pile)
    if n > 0 then
      local ids = room:getNCards(n, from)
      local id = room:askToChooseCard(player, {
        target = player,
        flag = { card_data = { { "tj030__yuanlve_" .. from, ids } } },
        skill_name = tj030__yuanlve.name,
        prompt = "#tj030__yuanlve-" .. from,
      })
      if not table.contains(ids, id) then
        id = ids[1]
      end
      U.premeditate(player, id, tj030__yuanlve.name, player)
    end
  end
end

tj030__yuanlve:addEffect("active", {
  anim_type = "control",
  prompt = "#tj030__yuanlve",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:getMark("tj030__yuanlve_active-phase") == 0 and not player:isJudgeAreaSealed()
  end,
  on_use = function(self, room, effect)
    -- own once-per-phase flag, so that the damaged trigger does not consume the active use
    room:setPlayerMark(effect.from, "tj030__yuanlve_active-phase", 1)
    doYuanlve(room, effect.from)
  end,
})

tj030__yuanlve:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj030__yuanlve.name) and not player:isJudgeAreaSealed()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj030__yuanlve.name,
      prompt = "#tj030__yuanlve",
    })
  end,
  on_use = function(self, event, target, player, data)
    doYuanlve(player.room, player)
  end,
})

tj030__yuanlve:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj030__yuanlve.name) then
      local n = #premeditateCards(player)
      return n > 0 and n >= player.maxHp
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = premeditateCards(player)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = tj030__yuanlve.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj030__yuanlve-cancel:::" .. data.card:toLogString(),
      cancelable = true,
      expand_pile = ids,
    })
    if #cards == 1 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, tj030__yuanlve.name, player, player)
    data:cancelCurrentTarget()
  end,
})

-- AI：出牌阶段直接发动（白拿两张蓄谋牌）
tj030__yuanlve:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 取消目标时的选牌询问转交
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    return { {}, {} }, 100
  end,
})

-- AI：受伤后发动
tj030__yuanlve:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

-- AI：被非友方用伤害牌或锦囊指定时，弃一张蓄谋牌取消之
tj030__yuanlve:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not (use and use.card and use.from) or ai:isFriend(use.from) then return {}, 0 end
    local card = use.card
    if not (card.is_damage_card or card.type == Card.TypeTrick) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return tj030__yuanlve
