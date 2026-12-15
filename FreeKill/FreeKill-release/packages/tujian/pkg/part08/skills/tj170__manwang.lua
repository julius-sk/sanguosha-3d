-- General: 谋孟获 (tj170__moumenghuo) / Skill: 蛮王 (tj170__manwang)
-- adapted from ol/pkg/ol_sp/skills/manwang.lua (FreeKill community package, GPL-3.0)
local tj170__manwang = fk.CreateSkill{
  name = "tj170__manwang",
  related_skills = { "tj170__panqin" },
  dynamic_desc = function(self, player)
    local choices = {}
    for i = 1, 4 - player:getMark(self.name), 1 do
      table.insert(choices, Fk:translate("tj170__manwang_inner"..i))
    end
    return "tj170__manwang_inner:"..table.concat(choices, "；")
  end,
}

Fk:loadTranslationTable{
  ["tj170__manwang"] = "蛮王",
  [":tj170__manwang"] = "出牌阶段，你可以弃置任意张牌并失去任意体力，然后依次执行前X项：1.获得“叛侵”；2.摸一张牌；3.获得一点护甲；4.摸两张牌并失去“叛侵”（X为你弃置的牌数和失去体力数之和）。",

  [":tj170__manwang_inner"] = "出牌阶段，你可以弃置任意张牌并失去任意体力，然后依次执行前X项：{1}（X为你弃置的牌数和失去体力数之和）。",
  ["tj170__manwang_inner1"] = "1.获得〖叛侵〗",
  ["tj170__manwang_inner2"] = "2.摸一张牌",
  ["tj170__manwang_inner3"] = "3.获得1点护甲",
  ["tj170__manwang_inner4"] = "4.摸两张牌并失去〖叛侵〗",

  ["#tj170__manwang"] = "蛮王：弃置任意张牌并失去任意体力（下方选择），依次执行〖蛮王〗的前等量项（剩余 %arg 项）",

}

local function doManwang(player, i)
  local room = player.room
  if i == 1 then
    room:handleAddLoseSkills(player, "tj170__panqin")
  elseif i == 2 then
    player:drawCards(1, "tj170__manwang")
  elseif i == 3 then
    room:changeShield(player, 1)
  elseif i == 4 then
    player:drawCards(2, "tj170__manwang")
    room:handleAddLoseSkills(player, "-tj170__panqin")
  end
end

tj170__manwang:addEffect("active", {
  anim_type = "special",
  prompt = function (self, player)
    return "#tj170__manwang:::"..(4 - player:getMark(tj170__manwang.name))
  end,
  min_card_num = 0,
  target_num = 0,
  -- 失去的体力数（牌面：弃置任意张牌并失去任意体力）
  interaction = function(self, player)
    return UI.Spin { from = 0, to = math.max(player.hp, 0) }
  end,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  feasible = function(self, player, selected, selected_cards)
    return #selected_cards + (tonumber(self.interaction.data) or 0) > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local lose = math.min(tonumber(self.interaction.data) or 0, math.max(player.hp, 0))
    local x = #effect.cards + lose
    if #effect.cards > 0 then
      room:throwCard(effect.cards, tj170__manwang.name, player, player)
    end
    if lose > 0 and not player.dead then
      room:loseHp(player, lose, tj170__manwang.name)
    end
    for i = 1, x, 1 do
      if i > 4 or player:getMark(tj170__manwang.name) > (4 - i) or player.dead then return end
      doManwang(player, i)
    end
  end,
})

-- AI：没有“叛侵”时每阶段一次，弃至多三张最不值钱的手牌（不弃桃、不掉体力），拿到叛侵/摸牌/护甲
tj170__manwang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    if p:hasSkill("tj170__panqin", true) or p:usedSkillTimes(self.skill_name, Player.HistoryPhase) > 0 then return nil end
    local items = 4 - p:getMark(self.skill_name)
    local hand = table.filter(p:getCardIds("h"), function(id)
      return not p:prohibitDiscard(id) and Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(hand, "keep_value")
    local n = math.min(items, 3, #hand)
    if n <= 0 then return nil end
    return { table.slice(hand, 1, n + 1), {}, 0 }, 50
  end,
})

return tj170__manwang
