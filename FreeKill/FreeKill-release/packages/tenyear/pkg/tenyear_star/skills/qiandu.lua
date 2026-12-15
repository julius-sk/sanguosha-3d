
local qiandu = fk.CreateSkill {
  name = "qiandu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["qiandu"] = "迁都",
  [":qiandu"] = "限定技，回合结束时，你可以回复〖数谏〗执行过的项数点体力，然后你交换两名角色装备区的牌，"..
  "并对装备区牌少的角色造成1点火焰伤害，令装备区牌多的角色摸你体力值张牌。",

  ["#qiandu-invoke"] = "迁都：你可以回复%arg点体力，然后交换两名角色的装备，对装备少的角色造成伤害，装备多的角色摸牌",
  ["#qiandu-choose"] = "迁都：交换两名角色的装备，然后对装备少的角色造成1点火焰伤害，装备多的角色摸牌",

  ["$qiandu1"] = "",
  ["$qiandu2"] = "",
}

qiandu:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiandu.name) and
      player:usedSkillTimes(qiandu.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = qiandu.name,
      prompt = "#qiandu-invoke:::"..#player:getTableMark(qiandu.name),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover{
      who = player,
      num = #player:getTableMark(qiandu.name),
      recoverBy = player,
      skillName = qiandu.name,
    }
    if player.dead or #room:getAlivePlayers(false) < 2 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 2,
      max_num = 2,
      targets = room:getAlivePlayers(false),
      skill_name = qiandu.name,
      prompt = "#qiandu-choose",
      cancelable = false,
    })
    room:swapAllCards(player, tos, qiandu.name, "e")
    local from, to
    if #tos[1]:getCardIds("e") < #tos[2]:getCardIds("e") then
      from, to = tos[1], tos[2]
    elseif #tos[1]:getCardIds("e") > #tos[2]:getCardIds("e") then
      from, to = tos[2], tos[1]
    end
    if from and not from.dead then
      room:damage {
        from = player,
        to = from,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = qiandu.name,
      }
    end
    if to and not to.dead and player.hp > 0 then
      to:drawCards(player.hp, qiandu.name)
    end
  end,
})

return qiandu
