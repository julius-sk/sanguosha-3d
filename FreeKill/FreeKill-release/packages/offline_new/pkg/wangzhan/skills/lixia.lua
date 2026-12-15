local lixia = fk.CreateSkill {
  name = "wzzz__lixia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["wzzz__lixia"] = "礼下",
  [":wzzz__lixia"] = "锁定技，其他角色的准备阶段，若你不在其攻击范围内，该角色须选择一项：" ..
  "1.令你摸一张牌；2.弃置你装备区内的一张牌，该角色失去1点体力。",

  ["wzzz__lixia_draw"] = "令 %src 摸一张牌",
  ["wzzz__lixia_loseHp"] = "弃置 %src 装备区内的一张牌并失去1点体力",

  ["$wzzz__lixia1"] = "将军真乃国之栋梁。",
  ["$wzzz__lixia2"] = "英雄可安身立命于交州之地。",
}

lixia:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(lixia.name) and target ~= player and target.phase == Player.Start and
      not target.dead and not target:inMyAttackRange(player)
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    table.insert(choices, "wzzz__lixia_draw:" .. player.id)
    if #player:getCardIds("e") > 0 then
      table.insert(choices, "wzzz__lixia_loseHp:" .. player.id)
    end
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = lixia.name,
    })
    if choice == "wzzz__lixia_draw:" .. player.id then
      player:drawCards(1, lixia.name)
    elseif choice == "wzzz__lixia_loseHp:" .. player.id then
      local id = room:askToChooseCard(target, {
        target = player,
        flag = "e",
        skill_name = lixia.name,
      })
      room:throwCard(id, lixia.name, player, target)
      if not target.dead then
        room:loseHp(target, 1, lixia.name, target)
      end
    end
  end,
})

return lixia
