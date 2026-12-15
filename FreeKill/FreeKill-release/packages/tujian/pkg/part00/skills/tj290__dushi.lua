-- General: 何太后 (tj290__hetaihou)
-- Skill: 毒逝 (tj290__dushi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/dushi.lua (GPL-3.0)
local tj290__dushi = fk.CreateSkill {
  name = "tj290__dushi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj290__dushi"] = "毒逝",
  [":tj290__dushi"] = "锁定技，①当你死亡时，你令一名其他角色获得此技能；②当你进入濒死状态时，其他角色不能在此次濒死结算中对你使用【桃】。",

  ["#tj290__dushi-choose"] = "毒逝：令一名其他角色获得“毒逝”",
}

tj290__dushi:addEffect(fk.Death, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj290__dushi.name, false, true)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p:hasSkill(tj290__dushi.name, true)
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj290__dushi-choose",
      skill_name = tj290__dushi.name,
      cancelable = false,
    })[1]
    room:handleAddLoseSkills(to, tj290__dushi.name)
  end,
})

tj290__dushi:addEffect(fk.EnterDying, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj290__dushi.name)
  end,
  on_refresh = function(self, event, target, player, data)
    player:broadcastSkillInvoke(tj290__dushi.name)
    player.room:notifySkillInvoked(player, tj290__dushi.name)
  end
})

tj290__dushi:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if card.name == "peach" and not player.dying then
      return table.find(Fk:currentRoom().alive_players, function(p)
        return p.dying and p:hasSkill(tj290__dushi.name) and p ~= player
      end)
    end
  end,
})

return tj290__dushi
