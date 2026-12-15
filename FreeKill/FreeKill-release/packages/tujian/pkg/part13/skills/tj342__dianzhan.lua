-- General: 族荀采 (tj342__zuxuncai) / Skill: 点盏 (tj342__dianzhan)
-- adapted from ol/pkg/menfa/skills/dianzhan.lua (FreeKill community packages, GPL-3.0)
-- 读法（见 status.json notes）：
-- * 依次执行 ①②③，某项无法执行（没有唯一目标 / 目标已横置或已死亡；没有此花色的牌）就停下，后面的项不再执行。
-- * ②“此花色的所有牌”= 手牌和装备区里此花色的牌（官方只重铸手牌）。
-- * 〖还阴〗①“倒置”后顺序变为 ③摸一张牌 → ②重铸 → ①横置。
local dianzhan = fk.CreateSkill{
  name = "tj342__dianzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj342__dianzhan"] = "点盏",
  [":tj342__dianzhan"] = "锁定技，当你每轮第一次使用一种花色的牌后，你依次执行以下所有项直到无法执行：①横置此牌的唯一目标；②重铸此花色的所有牌；③摸一张牌。",

  ["@tj342__dianzhan-round"] = "点盏",
}

dianzhan:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not (target == player and player:hasSkill(dianzhan.name)) then return false end
    local suit = data.card.suit
    if suit == Card.NoSuit then return false end
    local room = player.room
    local use_event = room.logic:getCurrentEvent()
    local first
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local u = e.data
      if u.from == player and u.card.suit == suit then
        first = e.id
        return true
      end
      return false
    end, Player.HistoryRound)
    return first == use_event.id
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local function chain()
      local to = data.tos and data.tos[1]
      if not to or not data:isOnlyTarget(to) or to.dead or to.chained then return false end
      to:setChainState(true)
      return true
    end
    local function recast()
      local ids = table.filter(player:getCardIds("he"), function(id)
        return Fk:getCardById(id):compareSuitWith(data.card)
      end)
      if #ids == 0 then return false end
      room:recastCard(ids, player, dianzhan.name)
      return true
    end
    local function draw()
      player:drawCards(1, dianzhan.name)
      return true
    end
    local steps = { chain, recast, draw }
    if player:getMark("@@tj342__haiyin_reversed") > 0 then
      steps = { draw, recast, chain }
    end
    for _, f in ipairs(steps) do
      if player.dead or not f() then break end
    end
  end,
})

dianzhan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(dianzhan.name, true) and data.card.suit ~= Card.NoSuit
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@tj342__dianzhan-round", data.card:getSuitString(true))
  end,
})

return dianzhan
