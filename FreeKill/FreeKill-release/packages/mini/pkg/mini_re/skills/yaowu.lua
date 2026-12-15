
local yaowu = fk.CreateSkill({
  name = "mini_mou__yaowu",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__yaowu"] = "耀武",
  [":mini_mou__yaowu"] = "锁定技，当你受到【杀】造成的伤害时，你摸一张牌，然后若此【杀】为红色，伤害来源回复1点体力或摸一张牌。",

  ["$mini_mou__yaowu1"] = "都没吃饱吗？再来个力气大的！",
  ["$mini_mou__yaowu2"] = "就这就这？你们真是太虚了！",
}

yaowu:addEffect(fk.DamageInflicted, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yaowu.name) and
      data.card and data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = yaowu.name
    local room = player.room
    player:drawCards(1, skillName)
    if data.card.color == Card.Red then
      local from = data.from
      if not (from and from:isAlive()) then
        return false
      end

      local choices = { "draw1" }
      if from:isWounded() then
        table.insert(choices, "recover")
      end
      if room:askToChoice(from, {
        choices = choices,
        skill_name = skillName,
      }) == "recover" then
        room:recover({
          who = from,
          num = 1,
          recoverBy = from,
          skillName = skillName,
        })
      else
        from:drawCards(1, skillName)
      end
    end
  end,
})

return yaowu
