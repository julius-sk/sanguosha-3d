-- General: 文鸯 (tj052__wenyang) / Skill: 椎锋 (tj052__chuifeng)
-- adapted from mobile/pkg/mobile_shiji/skills/chuifeng.lua (FreeKill community package, GPL-3.0)
local tj052__chuifeng = fk.CreateSkill {
  name = "tj052__chuifeng",
  tags = { Skill.AttachedKingdom },
  attached_kingdom = {"wei"},
}

Fk:loadTranslationTable{
  ["tj052__chuifeng"] = "椎锋",
  [":tj052__chuifeng"] = "魏势力技，出牌阶段限两次，你可以失去1点体力，视为使用一张【决斗】，此【决斗】对你造成伤害时，防止之，然后此技能本阶段失效。",

  ["#tj052__chuifeng"] = "椎锋：你可以失去1点体力，视为使用一张【决斗】",

}

tj052__chuifeng:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj052__chuifeng",
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedSkillTimes(tj052__chuifeng.name, Player.HistoryPhase) or -1
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local card = Fk:cloneCard("duel")
    card.skillName = tj052__chuifeng.name
    return card
  end,
  before_use = function(self, player, use)
    use.extra_data = use.extra_data or {}
    use.extra_data.tj052__chuifeng = player
    player.room:loseHp(player, 1, tj052__chuifeng.name)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(tj052__chuifeng.name, Player.HistoryPhase) < 2 and player.hp > 0
  end,
})
tj052__chuifeng:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and data.card and table.contains(data.card.skillNames, tj052__chuifeng.name) then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and (use_event.data.extra_data or {}).tj052__chuifeng == player
    end
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player.room:invalidateSkill(player, "tj052__chuifeng", "-phase")
  end,
})

-- AI：出牌阶段体力≥3 时，失去 1 点体力视为决斗收益最高的敌人。决斗对自己的伤害会被防止，所以只看决斗本身的收益，
-- 体力代价用「体力≥3」把关（失去体力按 200 计入收益的话电脑永远不用）。
tj052__chuifeng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" or ai.player.hp < 3 then return nil end
    local card = Fk:cloneCard("duel")
    card.skillName = self.skill_name
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if best then return { {}, { best } }, best_val end
  end,
})

return tj052__chuifeng
