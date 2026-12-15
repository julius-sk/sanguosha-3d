-- 谋黄权 (tj079__mouhuangquan) / 巧对 (tj079__qiaodui)
-- adapted from tenyear/pkg/tenyear_mou/skills/qiaodui.lua (FreeKill community package, GPL-3.0)

local tj079__qiaodui = fk.CreateSkill {
  name = "tj079__qiaodui",
}

Fk:loadTranslationTable {
  ["tj079__qiaodui"] = "巧对",
  [":tj079__qiaodui"] = "每回合限一次，你使用牌指定其他角色为目标/成为其他角色使用牌的目标后，你可交给一名其他角色至多两张牌，令此牌多结算一次/无效。",

  ["#qiaodui1-invoke"] = "巧对：交给一名角色至多两张牌，令你使用的%arg额外结算一次",
  ["#qiaodui2-invoke"] = "巧对：交给一名角色至多两张牌，令 %dest 使用的%arg无效",

}

tj079__qiaodui:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj079__qiaodui.name) and data.firstTarget and
        (data.card.type ~= Card.TypeEquip) and
        player:usedSkillTimes(tj079__qiaodui.name, Player.HistoryTurn) == 0 and
        table.find(data.use.tos, function(p)
          return p ~= player
        end) and
        not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 2,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj079__qiaodui.name,
      prompt = "#qiaodui1-invoke:::" .. data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, tj079__qiaodui.name, nil, false, player)
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

tj079__qiaodui:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj079__qiaodui.name) and
        data.card.type ~= Card.TypeEquip and
        player:usedSkillTimes(tj079__qiaodui.name, Player.HistoryTurn) == 0 and
        data.from ~= player and
        not player:isNude() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 2,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj079__qiaodui.name,
      prompt = "#qiaodui2-invoke::" .. data.from.id .. ":" .. data.card:toLogString(),
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, { tos = to, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards or {}
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, tj079__qiaodui.name, nil, false, player)
    data.use:setNullified()
  end,
})

-- AI：把一张最不值钱的牌交给队友（几乎无代价；没有队友才交给敌人，门槛更高）。
--   使用牌时：这张牌再结算一次的推演收益 > 0 才发动；成为目标时：这张牌对自己的推演收益明显为负才发动。
local function qiaoduiPlan(ai)
  if ai.mem.tj079__qiaodui ~= nil then return ai.mem.tj079__qiaodui end
  local plan = false
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  local use = e and e.data
  local cards = ai:getEnabledCards()
  if use and #cards > 0 then
    local to
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
    end
    local need = to and 40 or 150
    if not to then
      for _, p in ipairs(ai:getEnabledTargets()) do
        if ai:isEnemy(p) and p ~= use.from and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
      end
    end
    local v
    if ai.data[2]:startsWith("#qiaodui1") then
      v = ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = ai.player, tos = use.tos, card = use.card }
      end)
    else
      v = -ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = use.from, tos = { ai.player }, card = use.card }
      end)
    end
    if to and v > need then
      ai:sortCards(cards, "keep_value")
      plan = { to, { cards[1] } }
    end
  end
  ai.mem.tj079__qiaodui = plan
  return plan
end

tj079__qiaodui:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = qiaoduiPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = qiaoduiPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tj079__qiaodui
