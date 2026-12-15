
local zhiji = fk.CreateSkill {
  name = "ty_m__zhiji",
  tags = { Skill.Wake },
  related_skills = { "ty_m__guanxing" },
}

Fk:loadTranslationTable {
  ["ty_m__zhiji"] = "志继",
  [":ty_m__zhiji"] = "觉醒技，每个准备阶段，若你没有手牌，你选择一项：1.回复1点体力；2.摸两张牌。然后你减1点体力上限，获得〖观星〗。"..
  "若此时不是你的回合，你可以进行一次〖观星〗。",

  ["$ty_m__zhiji1"] = "",
  ["$ty_m__zhiji2"] = "",
}

zhiji:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhiji.name) and target.phase == Player.Start and
      player:usedSkillTimes(zhiji.name, Player.HistoryGame) == 0
  end,
  can_wake = function(self, event, target, player, data)
    return player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw2" }
    if player:isWounded() then
      table.insert(choices, "recover")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = zhiji.name,
    })
    if choice == "draw2" then
      player:drawCards(2, zhiji.name)
    else
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = zhiji.name
      }
    end
    if player.dead then return end
    room:changeMaxHp(player, -1)
    if player.dead then return false end
    room:handleAddLoseSkills(player, "ty_m__guanxing")
    if target ~= player then
      room:askToGuanxing(player, { cards = room:getNCards(5) })
    end
  end,
})

return zhiji
