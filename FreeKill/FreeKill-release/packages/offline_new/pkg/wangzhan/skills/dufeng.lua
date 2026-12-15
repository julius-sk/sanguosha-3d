
local dufeng = fk.CreateSkill {
  name = "wzzz__dufeng",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["wzzz__dufeng"] = "独锋",
  [":wzzz__dufeng"] = "限定技，出牌阶段开始时，你可以失去1点体力，令你本回合使用【杀】的次数+Y（Y为你已损失的体力值-1）。",

  ["#wzzz__dufeng-invoke"] = "独锋：你可以失去1点体力，本回合使用【杀】次数增加",

  ["$wzzz__dufeng1"] = "不畏死者，都随我来！",
  ["$wzzz__dufeng2"] = "大功当前，小损又何妨！",
}

dufeng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and target:hasSkill(dufeng.name) and player.phase == Player.Play and
      player:usedSkillTimes(dufeng.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = dufeng.name,
      prompt = "#wzzz__dufeng-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, dufeng.name, player)
    if player.dead then return end
    if player:getLostHp() > 1 then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", player:getLostHp() - 1)
    end
  end,
})

return dufeng
