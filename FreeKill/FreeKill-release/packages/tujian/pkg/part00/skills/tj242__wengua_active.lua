-- General: 徐氏 (tj242__xushi)
-- Skill: 问卦 (attached skill "tj242__wengua&" handed to the other players by tj242__wengua)
-- adapted from yj/pkg/yj2017/skills/wengua_active.lua (GPL-3.0)
local wengua_active = fk.CreateSkill {
  name = "tj242__wengua&",
}

Fk:loadTranslationTable{
  ["tj242__wengua&"] = "问卦",
  [":tj242__wengua&"] = "出牌阶段限一次，你可以交给徐氏一张牌并展示，若此牌是黑色锦囊牌，其加一点体力上限（最大为5）并回复1点体力，然后其可以将此牌置于牌堆顶或牌堆底，其与你从另一端各摸一张牌。",

  ["#tj242__wengua&"] = "问卦：交给徐氏一张牌并展示，其可以将此牌置于牌堆顶或牌堆底，你与其从另一端各摸一张牌",
}

wengua_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj242__wengua&",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    local targetRecorded = player:getTableMark("tj242__wengua_targets-phase")
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and p:hasSkill("tj242__wengua") and not table.contains(targetRecorded, p.id)
    end)
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj242__wengua") and
      not table.contains(player:getTableMark("tj242__wengua_targets-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "tj242__wengua")
    room:addTableMarkIfNeed(player, "tj242__wengua_targets-phase", target.id)
    local id = effect.cards[1]
    room:obtainCard(target, id, true, fk.ReasonGive, player, "tj242__wengua")
    if target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local skel = Fk.skill_skels["tj242__wengua"]
    if skel and skel.doWengua then
      skel.doWengua(room, target, player, id)
    end
  end,
})

-- AI（其他角色）：只帮队友徐氏：优先交黑色锦囊（其加上限/回血），否则交最不值钱的牌（随后双方各摸一张）。
wengua_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local to = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if not to then return end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    local bt = table.find(cards, function(id)
      local c = Fk:getCardById(id)
      return c.color == Card.Black and c.type == Card.TypeTrick
    end)
    if bt and (to.maxHp < 5 or to:isWounded()) then return { { bt }, { to } }, 200 end
    ai:sortCards(cards, "keep_value")
    if Fk:getCardById(cards[1]).trueName == "peach" then return end
    return { { cards[1] }, { to } }, 20
  end,
})

return wengua_active
