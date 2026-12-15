-- General: 贺齐 (tj235__heqi) / Skill: 奋威 (tj235__fenwei), derived skill of 绮胄 (tj235__qizhou)
-- adapted from standard_ex/pkg/general/skills/fenwei.lua (FreeKill community package, GPL-3.0)

local fenwei = fk.CreateSkill{
  name = "tj235__fenwei",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj235__fenwei"] = "奋威",
  [":tj235__fenwei"] = "限定技，当一张锦囊牌指定多个目标后，你可令此牌对其中任意个目标无效。",

  ["#tj235__fenwei-choose"] = "奋威：你可以令此%arg对任意个目标无效",

}

fenwei:addEffect(fk.TargetSpecified, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fenwei.name) and
      data.card.type == Card.TypeTrick and data.firstTarget and #data.use.tos > 1 and
      player:usedSkillTimes(fenwei.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data.use.tos,
      min_num = 1,
      max_num = #data.use.tos,
      prompt = "#tj235__fenwei-choose:::"..data.card:toLogString(),
      skill_name = fenwei.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(event:getCostData(self).tos)
  end,
})

-- AI: (limited) shield friends from a harmful multi-target trick, only when it covers 2+ friends or a weak friend
fenwei:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local use_event = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use_event and use_event.data.card
    if not (card and card.is_damage_card) then return {}, 0 end
    local friends = table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if #friends >= 2 or table.find(friends, function(p) return p.hp <= 1 end) then
      return friends, 1
    end
    return {}, 0
  end,
})

return fenwei
