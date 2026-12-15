-- General: 许贡 (tj248__xugong) / Skill: 暗杀 (tj248__ansha)
-- original。“刺”放在私有牌堆 tj248__ci（扣置 = 只有许贡看得到）；翻开的“刺”记在标记 @$tj248__ci_open 里，所有人可见。
-- ①的【刺杀】用 gamemode 包的 stab__slash（没有加载时退回普通【杀】），无距离限制、不计次数。
-- ②是强制效果（牌面没写“可以”），X 为该回合角色未废除且空着的装备栏数。
local ansha = fk.CreateSkill{
  name = "tj248__ansha",
}

Fk:loadTranslationTable{
  ["tj248__ansha"] = "暗杀",
  [":tj248__ansha"] = "每轮开始时，你可以将一张牌扣置于你的武将牌上，称为“刺”：1.当一张与“刺”花色点数均相同的牌置入弃牌堆后，你可以翻开此扣置的“刺”并视为使用一张无距离限制的刺【杀】，若造成伤害你可以重新扣置该“刺”；2.一名角色的回合结束时，若你的武将牌上有扣置的“刺”，你将手牌数摸至X张（X为该角色的空置装备栏数）。",

  ["tj248__ci"] = "刺",
  ["@$tj248__ci_open"] = "翻开的刺",
  ["#tj248__ansha-put"] = "暗杀：你可以将一张牌扣置于武将牌上，称为“刺”",
  ["#tj248__ansha-slash"] = "暗杀：%arg 进入弃牌堆，你可以翻开“刺”%arg2，视为使用一张无距离限制的刺【杀】",
  ["#tj248__ansha-recover"] = "暗杀：此【杀】造成了伤害，是否重新扣置该“刺”？",
  ["#tj248__ansha_open"] = "%from 翻开了“刺” %card",
}

local PILE = "tj248__ci"
local OPEN = "@$tj248__ci_open"

local M = {}
--- 扣置的“刺”
function M.hidden(player)
  local open = player:getTableMark(OPEN)
  return table.filter(player:getPile(PILE), function(id) return not table.contains(open, id) end)
end

local function slashName()
  return Fk.all_card_types["stab__slash"] and "stab__slash" or "slash"
end

ansha:addEffect(fk.RoundStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(ansha.name) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local ids = player.room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = true,
      skill_name = ansha.name, prompt = "#tj248__ansha-put", cancelable = true,
    })
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile(PILE, event:getCostData(self).cards, false, ansha.name, player, { player })
  end,
})

local function matchList(player, data)
  local ret = {}
  local hidden = M.hidden(player)
  for _, move in ipairs(data) do
    if move.toArea == Card.DiscardPile then
      for _, info in ipairs(move.moveInfo) do
        local c = Fk:getCardById(info.cardId)
        for _, ci in ipairs(hidden) do
          local cc = Fk:getCardById(ci)
          if cc.suit == c.suit and cc.number == c.number and cc.suit ~= Card.NoSuit then
            table.insert(ret, { info.cardId, ci })
          end
        end
      end
    end
  end
  return ret
end

ansha:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(ansha.name) and #matchList(player, data) > 0
  end,
  on_trigger = function(self, event, target, player, data)
    for _, pair in ipairs(matchList(player, data)) do
      if not player:hasSkill(ansha.name) or player.dead then break end
      if table.contains(M.hidden(player), pair[2]) then
        event:setCostData(self, { pair = pair })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local pair = event:getCostData(self).pair
    local use = player.room:askToUseVirtualCard(player, {
      name = slashName(),
      skill_name = ansha.name,
      prompt = "#tj248__ansha-slash:::" .. Fk:getCardById(pair[1]):toLogString() .. ":" .. Fk:getCardById(pair[2]):toLogString(),
      cancelable = true,
      extra_data = { bypass_distances = true, bypass_times = true, extraUse = true },
      skip = true,
    })
    if use then
      event:setCostData(self, { pair = pair, use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    local ci = cost.pair[2]
    room:addTableMarkIfNeed(player, OPEN, ci)
    room:sendLog{ type = "#tj248__ansha_open", from = player.id, card = { ci } }
    room:showCards({ ci }, player)
    local use = cost.use
    room:useCard(use)
    if use.damageDealt and next(use.damageDealt) ~= nil and not player.dead and
      table.contains(player:getPile(PILE), ci) and
      room:askToSkillInvoke(player, { skill_name = ansha.name, prompt = "#tj248__ansha-recover" }) then
      room:removeTableMark(player, OPEN, ci)
    end
  end,
})

ansha:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(ansha.name) and #M.hidden(player) > 0) then return false end
    local x = math.max(0, #target:getAvailableEquipSlots() - #target:getCardIds("e"))
    return player:getHandcardNum() < x
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local x = math.max(0, #target:getAvailableEquipSlots() - #target:getCardIds("e"))
    local n = x - player:getHandcardNum()
    if n > 0 then player:drawCards(n, ansha.name) end
  end,
})

-- “刺”离开武将牌后，翻开记录随之清除
ansha:addEffect(fk.AfterCardsMove, {
  can_refresh = function(self, event, target, player, data)
    return #player:getTableMark(OPEN) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local pile = player:getPile(PILE)
    local open = table.filter(player:getTableMark(OPEN), function(id) return table.contains(pile, id) end)
    player.room:setPlayerMark(player, OPEN, #open > 0 and open or 0)
  end,
})

-- AI：牌不少于 2 张时每轮扣置一张最不值钱的牌（不用【桃】）作“刺”；刺杀收益为正才用；造成伤害后总是重新扣置
local U12 = require "packages.tujian.pkg.part12.p12_util"
ansha:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #ai.player:getCardIds("he") < 2 or #cards == 0 then return {}, 0 end
    return U12.aiCheapest(ai, cards, 1), 1
  end,
})
ansha:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    return U12.aiVirtualThink(self, ai, 0)
  end,
})
ansha:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return ansha
