-- General: derived skill (granted by another skill of this part)  Skill: tj098__qingnang ()
-- adapted from sxrm/pride/skills/qingnang.lua
local qingnang = fk.CreateSkill {
  name = "tj098__qingnang",
}

Fk:loadTranslationTable{
  ["tj098__qingnang"] = "青囊",
  [":tj098__qingnang"] = "出牌阶段限一次，你可以弃置一张手牌并选择一名已受伤的魔关羽，然后其回复1点体力。",

  ["#tj098__qingnang-active"] = "发动 青囊，弃置一张手牌并选择一名已受伤的魔关羽，其回复1点体力",
}

qingnang:addEffect("active", {
  anim_type = "support",
  prompt = "#tj098__qingnang-active",
  max_phase_use_time = 1,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select) and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:getMark("tj098__weiwo_owner_" .. self.name) == to_select.id and to_select:isWounded()
  end,
  target_num = 1,
  card_num = 1,
  on_use = function(self, room, effect)
    local from = effect.from
    local to = effect.tos[1]
    room:throwCard(effect.cards, qingnang.name, from, from)
    if to:isAlive() and to:isWounded() then
      room:recover({
        who = to,
        num = 1,
        recoverBy = from,
        skillName = qingnang.name,
      })
    end
  end,
})

-- AI (batch3): heal a friendly wounded 魔关羽 with the cheapest hand card.
qingnang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local to = table.find(ai.room.alive_players, function(p)
      return player:getMark("tj098__weiwo_owner_" .. self.skill_name) == p.id and p:isWounded() and ai:isFriend(p)
    end)
    local cards = table.filter(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    if not to or #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    return { { cards[1] }, { to } }, 100
  end,
})

return qingnang
