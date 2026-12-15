local pozhen = fk.CreateSkill{
  name = "pozhen",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable{
  ["pozhen"] = "破阵",
  [":pozhen"] = "持恒技，你对其他角色造成伤害后，令其选择一项其本回合未选择过的选项：1.你对其使用牌无距离次数限制；"..
  "2.其交给你一个区域里所有牌；3.其体力上限调整至1且失去所有技能。",

  ["pozhen1"] = "%src 对你使用牌无距离次数限制",
  ["pozhen2"] = "其交给 %src 一个区域里所有牌",
  ["pozhen3"] = "体力上限调整至1且失去所有技能",
  ["#pozhen-give"] = "破阵：交给 %src 一个区域里所有牌",
}

pozhen:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pozhen.name) and
      data.to ~= player and not data.to.dead and
      #(player:getTableMark("pozhen-turn")[data.to] or {}) < 3
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    local selected = player:getTableMark("pozhen-turn")[data.to] or {}
    if not table.contains(selected, "pozhen1") then
      table.insert(choices, "pozhen1:"..player.id)
    end
    if not table.contains(selected, "pozhen2") and not data.to:isAllNude() then
      table.insert(choices, "pozhen2:"..player.id)
    end
    if not table.contains(selected, "pozhen3") then
      table.insert(choices, "pozhen3")
    end
    if #choices == 0 then return end
    local choice = room:askToChoice(data.to, {
      choices = choices,
      all_choices = { "pozhen1:"..player.id, "pozhen2:"..player.id, "pozhen3" },
      skill_name = pozhen.name,
    })
    table.insert(selected, string.sub(choice, 1, 7))
    local mark = player:getTableMark("pozhen-turn")
    mark[data.to] = selected
    room:setPlayerMark(player, "pozhen-turn", mark)
    if choice:startsWith("pozhen1") then
      room:addTableMarkIfNeed(player, pozhen.name, data.to)
    elseif choice:startsWith("pozhen2") then
      choices = {}
      if not data.to:isKongcheng() then
        table.insert(choices, "$Hand")
      end
      if #data.to:getCardIds("e") > 0 then
        table.insert(choices, "$Equip")
      end
      if #data.to:getCardIds("j") > 0 then
        table.insert(choices, "$Judge")
      end
      choice = room:askToChoice(data.to, {
        choices = choices,
        skill_name = pozhen.name,
        prompt = "#pozhen-give:"..player.id,
      })
      local cards = {}
      if choice == "$Hand" then
        cards = data.to:getCardIds("h")
      elseif choice == "$Equip" then
        cards = data.to:getCardIds("e")
      elseif choice == "$Judge" then
        cards = data.to:getCardIds("j")
      end
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, pozhen.name, nil, false, data.to)
    elseif choice == "pozhen3" then
      room:changeMaxHp(data.to, 1 - data.to.maxHp)
      if not data.to.dead then
        room:handleAddLoseSkills(data.to, "-"..table.concat(data.to:getSkillNameList(), "|-"))
      end
    end
  end,
})

pozhen:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return card and to and table.contains(player:getTableMark(pozhen.name), to)
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return card and to and table.contains(player:getTableMark(pozhen.name), to)
  end,
})
return pozhen
