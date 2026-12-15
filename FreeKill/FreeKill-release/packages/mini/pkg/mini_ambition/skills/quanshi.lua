local quanshi = fk.CreateSkill {
  name = "quanshi",
}

Fk:loadTranslationTable{
  ["quanshi"] = "权时",
  [":quanshi"] = "每回合限一次，当你受到伤害后，你可以获得X张点数6~9的牌（X为〖济时〗描述中的基本牌名数），" ..
  "若如此做，你可以交给伤害来源其中任意张牌，然后获得造成伤害的牌（交出牌的牌名字数之和不能小于造成伤害的牌名字数）。",

  ["#quanshi-invoke"] = "权时：你可获得%arg张点数6~9的牌",
  ["#quanshi-choose"] = "权时：你可交给 %dest 其中至少一张牌名字数之和不小于%arg的牌，获得造成伤害的牌",

  ["$quanshi1"] = "操任天下之智力，以道御之，无所不可！",
  ["$quanshi2"] = "扫定群寇，匡汉勤皇，今奉陛下重兴汉室！",
}

quanshi:addAuxActiveSkill("#quanshi_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    return table.contains(self.cards, to_select)
  end,
  target_filter = Util.FalseFunc,
  feasible = function(self, player, selected, selected_cards)
    local nameLengthChosen = 0
    for _, id in ipairs(selected_cards) do
      nameLengthChosen = nameLengthChosen + Fk:getCardById(id):getNameLength()
      if nameLengthChosen >= self.nameLength then
        return true
      end
    end

    return false
  end,
})

quanshi:addEffect(fk.Damaged, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(quanshi.name) and
      player:usedSkillTimes(quanshi.name) == 0 and
      player:hasSkill("jishic", true)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(
      player,
      {
        skill_name = quanshi.name,
        prompt = "#quanshi-invoke:::" .. #player:getTableMark("@$jishic")
      }
    )
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = quanshi.name
    local room = player.room
    local cards = room:getCardsFromPileByRule(".|6~9", #player:getTableMark("@$jishic"))
    if #cards > 0 then
      room:obtainCard(player, cards, true, fk.ReasonPrey, player, skillName)
    end

    if
      player:isAlive() and
      data.card and
      data.from and
      data.from:isAlive()
    then
      local canGive = table.filter(cards, function(id) return table.contains(player:getCardIds("he"), id) end)
      if not canGive then
        return false
      end

      local nameLength = data.card:getNameLength()
      local success, dat = room:askToUseActiveSkill(
        player,
        {
          skill_name = "#quanshi_active",
          prompt = "#quanshi-choose::" .. data.from.id .. ":" .. nameLength,
          extra_data = {
            cards = canGive,
            nameLength = nameLength,
          }
        }
      )

      if success and dat and dat.cards then
        room:obtainCard(data.from, dat.cards, true, fk.ReasonGive, player, skillName)
        if player:isAlive() and room:getCardArea(data.card) == Card.Processing then
          room:obtainCard(player, data.card, true, fk.ReasonPrey, player, skillName)
        end
      end
    end
  end,
})

return quanshi
