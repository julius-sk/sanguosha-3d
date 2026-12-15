
local kuangli = fk.CreateSkill {
  name = "ofl__kuangli",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__kuangli"] = "狂戾",
  [":ofl__kuangli"] = "锁定技，当你使用伤害牌指定其他角色为目标后，你弃置你和目标角色各一张牌，若类别相同，此牌伤害+1；"..
  "若类别不同，你摸两张牌。若为你的回合外，多弃置目标角色一张牌。",

  ["#ofl__kuangli-discard"] = "狂戾：请弃置 %dest %arg张牌",
}

kuangli:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kuangli.name) and
      data.card.is_damage_card and data.to ~= player
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards1, cards2 = {}, {}
    cards1 = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = kuangli.name,
      prompt = "#ofl__kuangli-discard::"..player.id..":1",
      cancelable = false,
    })
    if player.dead then return end
    if not data.to:isNude() and not data.to.dead then
      local n = room:getCurrent() == player and 1 or 2
      cards2 = room:askToChooseCards(player, {
        min = n,
        max = n,
        target = data.to,
        flag = "he",
        skill_name = kuangli.name,
        prompt = "#ofl__kuangli-discard::"..data.to.id..":"..n,
      })
      room:throwCard(cards2, kuangli.name, data.to, player)
    end
    if #cards1 == 0 then return end
    if table.find(cards2, function (id)
      return Fk:getCardById(id).type == Fk:getCardById(cards1[1]).type
    end) then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
    if not player.dead and
      table.find(cards2, function (id)
        return Fk:getCardById(id).type ~= Fk:getCardById(cards1[1]).type
      end) then
      player:drawCards(2, kuangli.name)
    end
  end,
})

return kuangli
