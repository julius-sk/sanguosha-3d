-- General: tj115__mouxushu (谋徐庶)  Skill: 荐言
-- adapted from standard_ex/pkg/general/skills/jianyan.lua (FreeKill community package, GPL-3.0)
-- 与官方的差别：类别、颜色、牌名字数三项各限一次；可以给任意角色；
-- 第一张亮出的牌就符合时获得两张不计入手牌上限的【影】。

local jianyan = fk.CreateSkill{
  name = "tj115__jianyan",
}

local U = require "packages.utility.utility"

Fk:loadTranslationTable{
  ["tj115__jianyan"] = "荐言",
  [":tj115__jianyan"] = "出牌阶段每项各限一次，你可以选择一种牌的类别、颜色或牌名字数，然后亮出牌堆顶一张牌直到符合要求并令一名角色获得此牌。若第一次亮出的牌符合声明，你获得两张【影】且不计入手牌上限。",

  ["#tj115__jianyan"] = "荐言：声明一种类别、颜色或牌名字数，亮出牌堆顶的牌直到符合，令一名角色获得之",
  ["#tj115__jianyan-give"] = "荐言：令一名角色获得%arg",
  ["tj115__jianyan_len1"] = "牌名一个字",
  ["tj115__jianyan_len2"] = "牌名两个字",
  ["tj115__jianyan_len3"] = "牌名三个字",
  ["tj115__jianyan_len4"] = "牌名四个字",
  ["tj115__jianyan_len5"] = "牌名五个字",
  ["@@tj115__jianyan-inhand"] = "荐言",
}

local GROUPS = {
  type = { "basic", "trick", "equip" },
  color = { "black", "red" },
  len = { "tj115__jianyan_len1", "tj115__jianyan_len2", "tj115__jianyan_len3", "tj115__jianyan_len4", "tj115__jianyan_len5" },
}
local ORDER = { "type", "color", "len" }

local function groupOf(choice)
  for g, list in pairs(GROUPS) do
    if table.contains(list, choice) then return g end
  end
end

---@param c Card
---@param choice string
local function matches(c, choice)
  local g = groupOf(choice)
  if g == "type" then
    return c:getTypeString() == choice
  elseif g == "color" then
    return c:getColorString() == choice
  elseif g == "len" then
    return Fk:translate(c.trueName, "zh_CN"):len() == tonumber(choice:sub(-1))
  end
  return false
end

local function choicesOf(player)
  local used = player:getTableMark("tj115__jianyan-phase")
  local all, ok = {}, {}
  for _, g in ipairs(ORDER) do
    for _, ch in ipairs(GROUPS[g]) do
      table.insert(all, ch)
      if not table.contains(used, g) then table.insert(ok, ch) end
    end
  end
  return ok, all
end

jianyan:addEffect("active", {
  anim_type = "support",
  prompt = "#tj115__jianyan",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return #player:getTableMark("tj115__jianyan-phase") < 3
  end,
  card_filter = Util.FalseFunc,
  interaction = function(self, player)
    local ok, all = choicesOf(player)
    return UI.ComboBox { choices = ok, all_choices = all }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = self.interaction.data
    local ok = choicesOf(player)
    if not table.contains(ok, choice) then choice = ok[1] end
    if not choice then return end
    room:addTableMark(player, "tj115__jianyan-phase", groupOf(choice))
    -- 牌堆和弃牌堆里都没有符合的牌就不亮了（否则会一直翻下去）
    local exists = table.find(room.draw_pile, function(id) return matches(Fk:getCardById(id), choice) end) or
      table.find(room.discard_pile, function(id) return matches(Fk:getCardById(id), choice) end)
    if not exists then return end
    local card
    local cards = {}
    local first = true
    local hit_first = false
    while true do
      local id = room:getNCards(1)[1]
      room:turnOverCardsFromDrawPile(player, { id }, jianyan.name)
      room:delay(300)
      local c = Fk:getCardById(id)
      if matches(c, choice) then
        card = c
        hit_first = first
        break
      else
        table.insert(cards, id)
      end
      first = false
    end
    local target = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#tj115__jianyan-give:::" .. card:toLogString(),
      skill_name = jianyan.name,
      cancelable = false,
    })[1] or player
    room:moveCardTo(card, Player.Hand, target, fk.ReasonGive, jianyan.name, nil, true, player)
    room:cleanProcessingArea(cards)
    if hit_first and not player.dead then
      room:moveCardTo(U.getShade(room, 2), Card.PlayerHand, player, fk.ReasonJustMove, jianyan.name, nil, true, player,
        "@@tj115__jianyan-inhand")
    end
  end,
})

jianyan:addEffect("maxcards", {
  exclude_from = function(self, player, card)
    return card:getMark("@@tj115__jianyan-inhand") > 0
  end,
})

-- AI：三项依次用（类别选锦囊、颜色选红、字数选一个字），纯收益
jianyan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 发动中的选人询问转交
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local ok = choicesOf(ai.player)
    for _, ch in ipairs({ "trick", "red", "tj115__jianyan_len1" }) do
      if table.contains(ok, ch) then
        ai.handler:update("Interaction", "1", "update", ch)
        return { {}, {}, ch }, 100
      end
    end
  end,
})

-- AI：亮出的牌给自己；有手牌很少（<=1）且比自己少至少 2 张的友方时给他
jianyan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player, best = ai.player, ai.player
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p ~= player and ai:isFriend(p) and p:getHandcardNum() <= 1 and p:getHandcardNum() + 2 <= player:getHandcardNum()
        and (best == player or p:getHandcardNum() < best:getHandcardNum()) then
        best = p
      end
    end
    return { best }, 1
  end,
})

return jianyan
