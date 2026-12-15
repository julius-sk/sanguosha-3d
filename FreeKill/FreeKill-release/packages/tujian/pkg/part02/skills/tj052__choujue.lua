-- General: 文鸯 (tj052__wenyang) / Skill: 仇决 (tj052__choujue)
-- adapted from mobile/pkg/mobile_shiji/skills/choujue.lua (FreeKill community package, GPL-3.0)
local choujue = fk.CreateSkill {
  name = "tj052__choujue",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj052__choujue"] = "仇决",
  ["#tj052__choujue-kingdom"] = "仇决：是否将势力变更为 %arg ？",
  [":tj052__choujue"] = "锁定技，当你杀死其他角色后，你增加1点体力上限并摸两张牌，然后本回合“却敌”的可发动次数+1，且你选择是否变换势力。",

}

choujue:addEffect(fk.Deathed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(choujue.name) and data.killer == player and target ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    player:drawCards(2, choujue.name)
    if player.dead then return end
    room:addPlayerMark(player, "tj052__choujue_buff-turn", 1)
    -- 变换势力: switch between the two kingdoms of this general (wei / wu)
    local to_kingdom = player.kingdom == "wei" and "wu" or "wei"
    if room:askToSkillInvoke(player, {
      skill_name = choujue.name,
      prompt = "#tj052__choujue-kingdom:::"..to_kingdom,
    }) then
      room:changeKingdom(player, to_kingdom, true)
    end
  end,
})

-- AI（锁定技内的选择）：体力≥3 时当魏（椎锋要失去体力），体力低时当吴（冲坚用装备牌出杀/酒）。
choujue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local want = ai.player.hp >= 3 and "wei" or "wu"
    return ai.player.kingdom ~= want
  end,
})

return choujue
