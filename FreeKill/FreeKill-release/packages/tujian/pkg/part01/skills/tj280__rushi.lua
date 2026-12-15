-- General: tj280__moujiaxu (谋贾诩)  Skill: tj280__rushi (入世)
-- adapted from tenyear/pkg/tenyear_mou/skills/rushi.lua (GPL-3.0)

-- inlined from utility/utility.lua (Utility.SetSwitchSkillState, GPL-3.0) so this file has no package dependency
local function setSwitchSkillState(player, skill_name, switch_state)
  if switch_state == nil then
    switch_state = player:getSwitchSkillState(skill_name, true)
  end
  if player:getSwitchSkillState(skill_name, true) == switch_state then
    player.room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. skill_name, switch_state)
    player:setSkillUseHistory(skill_name, 0, Player.HistoryGame)
  end
end
local tj280__rushi = fk.CreateSkill {
  name = "tj280__rushi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["tj280__rushi"] = "入世",
  [":tj280__rushi"] = "限定技，出牌阶段，你可以将体力值，手牌数和“覆谋”技能状态调整为记录值，然后令“覆谋”视为未发动过。",

  ["#tj280__rushi"] = "入世：将体力值调整为%arg、手牌数调整为%arg2",

}


tj280__rushi:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player)
    return "#tj280__rushi:::" .. player:getMark("tj280__sushen_hp") .. ":" .. player:getMark("tj280__sushen_handcardnum")
  end,
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj280__rushi.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local n = player.hp - player:getMark("tj280__sushen_hp")
    if n > 0 then
      room:loseHp(player, n, tj280__rushi.name)
    elseif n < 0 and player:isWounded() then
      room:recover {
        who = player,
        num = math.min(-n, player:getLostHp()),
        recoverBy = player,
        skillName = tj280__rushi.name
      }
    end
    if player.dead then return end
    n = player:getHandcardNum() - player:getMark("tj280__sushen_handcardnum")
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = tj280__rushi.name,
        cancelable = false,
      })
    elseif n < 0 then
      player:drawCards(-n, tj280__rushi.name)
    end
    if player:hasSkill("tj280__fumou", true) then
      local switch_state = player:getMark("tj280__sushen_state") == "yang" and 0 or 1
      setSwitchSkillState(player, "tj280__fumou", switch_state)
      if player:usedSkillTimes("tj280__fumou", Player.HistoryPhase) > 0 then
        player:setSkillUseHistory("tj280__fumou", 0, Player.HistoryPhase)
      end
    end
  end,
})

-- AI：按记录值算回血（每点 200）和补牌（每张 30）的净收益，超过 150 才用；会掉体力的情况不用。
tj280__rushi:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local player = ai.player
    local dhp = math.min(player:getMark("tj280__sushen_hp"), player.maxHp) - player.hp
    if dhp < 0 then return nil end
    local v = dhp * 200 + (player:getMark("tj280__sushen_handcardnum") - player:getHandcardNum()) * 30
    if v > 150 then return { {}, {} }, v end
  end,
})

return tj280__rushi
