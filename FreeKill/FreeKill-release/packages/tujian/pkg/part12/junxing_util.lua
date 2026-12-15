-- 满宠「峻刑」的效果，供峻刑本体和「御策」（均猜对后发动一次峻刑）共用。original.
local U12 = require "packages.tujian.pkg.part12.p12_util"

local J = {}
J.NAME = "tj031__junxing"

--- 本回合还没被删除的比较项（①花色 ②类别 ③字数）
---@param player ServerPlayer
function J.criteria(player)
  local removed = player:getTableMark("tj031__junxing_removed-turn")
  return table.filter({ "suit", "type", "len" }, function(c) return not table.contains(removed, c) end)
end

--- 本回合不能再选的角色
---@param player Player
---@param to Player
function J.banned(player, to)
  return table.contains(player:getTableMark("tj031__junxing_ban-turn"), to.id)
end

local function same(a, b, crit)
  if crit == "suit" then return a.suit ~= Card.NoSuit and a.suit == b.suit end
  if crit == "type" then return a.type == b.type end
  return a:getNameLength() == b:getNameLength()
end

local function optionA(room, target, x)
  if not target:isNude() then
    room:askToDiscard(target, {
      min_num = math.min(x, #target:getCardIds("he")),
      max_num = x,
      include_equip = true,
      skill_name = J.NAME,
      cancelable = false,
      prompt = "#tj031__junxing-A:::" .. x,
    })
  end
  if not target.dead then
    room:loseHp(target, 1, J.NAME)
  end
end

local function optionB(room, target, x)
  target:turnOver()
  if not target.dead then
    target:drawCards(x, J.NAME)
  end
end

--- 执行一次峻刑：已经选好要弃置的牌 card_id 和目标 target。
---@param player ServerPlayer
---@param target ServerPlayer
---@param card_id integer
function J.resolve(player, target, card_id)
  local room = player.room
  room:addPlayerMark(player, "@tj031__junxing-turn", 1)
  local x = player:getMark("@tj031__junxing-turn")
  local counts = table.simpleClone(player:getTableMark("tj031__junxing_count-turn"))
  counts[tostring(target.id)] = (counts[tostring(target.id)] or 0) + 1
  room:setPlayerMark(player, "tj031__junxing_count-turn", counts)
  local nth = counts[tostring(target.id)]

  local card = Fk:getCardById(card_id)
  local ref = card:clone(card.suit, card.number) -- 弃置后仍按原牌比较
  room:throwCard(card_id, J.NAME, player, player)
  if target.dead then return end

  local crit = J.criteria(player)
  local ids = {}
  if not player.dead then
    ids = table.filter(target:getCardIds("he"), function(id)
      local c = Fk:getCardById(id)
      return table.find(crit, function(k) return same(c, ref, k) end) ~= nil
    end)
  end
  local given = {}
  if #ids > 0 then
    local crit_names = table.concat(table.map(crit, function(k) return Fk:translate("tj031__junxing_crit_" .. k) end), "/")
    given = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = J.NAME,
      pattern = U12.idPattern(ids),
      prompt = "#tj031__junxing-give:" .. player.id .. "::" .. ref:toLogString() .. ":" .. crit_names,
      cancelable = true,
    })
  end
  if #given > 0 then
    -- 交了牌就免罚（第二次也一样）
    room:moveCardTo(given, Card.PlayerHand, player, fk.ReasonGive, J.NAME, nil, false, target)
    if nth >= 2 then room:addTableMarkIfNeed(player, "tj031__junxing_ban-turn", target.id) end
    return
  end
  if nth >= 2 then
    -- 本回合第二次对同一角色发动且其没交牌：其选择Ⓐ或Ⓑ（只罚这一次，用户 2026-12-13 裁定），之后本回合不能再选择此角色
    room:addTableMarkIfNeed(player, "tj031__junxing_ban-turn", target.id)
    local choice = room:askToChoice(target, {
      choices = { "tj031__junxing_A:::" .. x, "tj031__junxing_B:::" .. x },
      skill_name = J.NAME,
      prompt = "#tj031__junxing-AB:::" .. x,
    })
    if choice:startsWith("tj031__junxing_A") then
      optionA(room, target, x)
    else
      optionB(room, target, x)
    end
  else
    optionA(room, target, x)
  end
  crit = J.criteria(player)
  if #crit > 0 and not player.dead then
    local k = table.random(crit)
    room:addTableMark(player, "tj031__junxing_removed-turn", k)
    room:addTableMark(player, "@tj031__junxing_removed-turn", "tj031__junxing_crit_" .. k)
  end
end

Fk:loadTranslationTable{
  ["tj031__junxing_crit_suit"] = "花色",
  ["tj031__junxing_crit_type"] = "类别",
  ["tj031__junxing_crit_len"] = "字数",
  ["@tj031__junxing-turn"] = "峻刑",
  ["@tj031__junxing_removed-turn"] = "峻刑已删",
  ["tj031__junxing_A"] = "Ⓐ弃置%arg张牌并失去1点体力",
  ["tj031__junxing_B"] = "Ⓑ翻面，然后摸%arg张牌",
  ["#tj031__junxing-AB"] = "峻刑：选择一项（X=%arg）",
  ["#tj031__junxing-A"] = "峻刑：弃置%arg张牌（然后失去1点体力）",
  ["#tj031__junxing-give"] = "峻刑：交给 %src 一张与%arg %arg2相同的牌，否则弃牌并失去1点体力",
}

return J
