-- General: 桓阶 (tj086__huanjie) / Skill: 谏立
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianli.lua
local jianli = fk.CreateSkill {
  name = "tj086__jianli",
}

Fk:loadTranslationTable{
  ["tj086__jianli"] = "谏立",
  [":tj086__jianli"] = "出牌阶段限两次，你可以交给一名其他角色至多两张牌并令其可以使用一张手牌，若其未造成伤害，其对你造成1点伤害。",

  ["#tj086__jianli-active"] = "谏立：你可交给一名其他角色至多两张牌，然后其可使用手牌，若其未使用牌造成伤害，你受到伤害",
  ["#tj086__jianli-use"] = "谏立：你可使用一张手牌，若你未使用牌造成伤害，%src 受到你造成的伤害",

}

jianli:addEffect("active", {
  times = function(self, player)
    return 2 - player:usedSkillTimes(jianli.name, Player.HistoryPhase)
  end,
  prompt = "#tj086__jianli-active",
  min_card_num = 1,
  max_card_num = 2,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(jianli.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 2
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = jianli.name
    local from = effect.from
    local to = effect.tos[1]

    room:obtainCard(to, effect.cards, false, fk.ReasonGive, from, skillName)
    if not to:isAlive() then
      return false
    end

    local use = room:askToUseRealCard(
      to,
      {
        pattern = ".|.|.|hand",
        skill_name = skillName,
        prompt = "#tj086__jianli-use:" .. from.id,
      }
    )

    if not (use and use.damageDealt) and from:isAlive() then
      room:damage{
        from = to,
        to = from,
        damage = 1,
        skillName = skillName,
      }
    end
  end,
})

-- AI: hand 1-2 cheap cards to a friend who can then attack with them. The friend damages me unless it deals
-- damage, so only when I can afford 1 hp (hp >= 3) and only once per phase.
jianli:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    if player.hp < 3 or player:usedSkillTimes(self.skill_name, Player.HistoryPhase) > 0 then return end
    local cards = ai:getEnabledCards()
    if #cards < 2 then return end
    ai:sortCards(cards, "keep_value")
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if not best then return end
    return { table.slice(cards, 1, 3), { best } }, 30
  end,
})

return jianli
