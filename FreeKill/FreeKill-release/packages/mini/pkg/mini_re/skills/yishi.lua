local yishi = fk.CreateSkill {
  name = "mini__yishi",
}

Fk:loadTranslationTable{
  ["mini__yishi"] = "义释",
  [":mini__yishi"] = "当你对其他角色造成伤害时，你可以令此伤害-1，若其场上有装备牌，你获得其装备区里的一张牌，否则你弃置其一张牌并摸一张牌。",

  ["#mini__yishi-get"] = "义释：是否令对 %dest 造成的伤害-1，获得其装备区里的一张牌？",
  ["#mini__yishi-discard"] = "义释：是否令对 %dest 造成的伤害-1，弃置其一张牌并摸一张牌？",

  ["$mini__yishi1"] = "虽有违将令，忠亦不得不报恩情！",
  ["$mini__yishi2"] = "老夫以忠为名，却亦识知义也！",
}

yishi:addEffect(fk.DamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yishi.name) and
      data.to ~= player
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = yishi.name,
      prompt = (#data.to:getCardIds("e") == 0 and "#mini__yishi-discard::" or "#mini__yishi-get::") .. data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:changeDamage(-1)
    local to = data.to
    if #to:getCardIds("e") > 0 then
      local card = room:askToChooseCard(player,{
        target = to,
        flag = "e",
        skill_name = yishi.name,
      })
      room:obtainCard(player, card, true, fk.ReasonPrey, player, yishi.name)
    elseif not to:isKongcheng() then
      local card = room:askToChooseCard(player,{
        target = to,
        flag = "h",
        skill_name = yishi.name,
      })
      room:throwCard(card, yishi.name, to, player)
      if player:isAlive() then
        player:drawCards(1, yishi.name)
      end
    end
  end,
})

return yishi
