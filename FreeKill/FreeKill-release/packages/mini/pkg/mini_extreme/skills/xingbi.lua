local xingbi = fk.CreateSkill {
  name = "miniex__xingbi",
  tags = { Skill.Compulsory },
  related_skills = { "miniex__chizu" },
  dynamic_desc = function (self, player)
    local choices = {}
    for i = 1, 3, 1 do
      if not table.contains(player:getTableMark("miniex__xingbi-round"), i) then
        table.insert(choices, Fk:translate("miniex__xingbi"..i))
      else
        table.insert(choices, "<font color=\'gray\'>"..Fk:translate("miniex__xingbi"..i).."</font>")
      end
    end
    return "miniex__xingbi_inner:"..table.concat(choices, "；")
  end,
}

Fk:loadTranslationTable{
  ["miniex__xingbi"] = "兴愎",
  [":miniex__xingbi"] = "锁定技，当你使用【杀】或锦囊牌结算结束后，你依次执行本轮未执行过的一项："..
  "1.获得一张你手牌中没有的类别的牌；2.重铸任意张类别相同的牌；3.获得〖赤族〗并横置。",

  [":miniex__xingbi_inner"] = "锁定技，当你使用【杀】或锦囊牌结算结束后，你依次执行本轮未执行过的一项：{1}。",

  ["miniex__xingbi1"] = "1.获得一张你手牌中没有的类别的牌",
  ["miniex__xingbi2"] = "2.重铸任意张类别相同的牌",
  ["miniex__xingbi3"] = "3.获得〖赤族〗并横置",

  ["#miniex__xingbi-recast"] = "兴愎：重铸任意张类别相同的牌",

  ["$miniex__xingbi1"] = "",
  ["$miniex__xingbi2"] = "",
}

xingbi:addAuxActiveSkill("#miniex__xingbi_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    else
      return table.every(selected, function(id)
        return Fk:getCardById(to_select).type == Fk:getCardById(id).type
      end)
    end
  end,
})

xingbi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xingbi.name) and
      (data.card.trueName == "slash" or data.card.type == Card.TypeTrick) and #player:getTableMark("miniex__xingbi-round") < 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not table.contains(player:getTableMark("miniex__xingbi-round"), 1) then
      local types = { "basic", "trick", "equip" }
      for _, id in ipairs(player:getCardIds("h")) do
        table.removeOne(types, Fk:getCardById(id):getTypeString())
      end
      if #types > 0 then
        local cards = room:getCardsFromPileByRule(".|.|.|.|.|"..table.concat(types, ","))
        if #cards > 0 then
          room:addTableMark(player, "miniex__xingbi-round", 1)
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, xingbi.name, nil, false, player)
          return
        end
      end
    end
    if not table.contains(player:getTableMark("miniex__xingbi-round"), 2) and not player:isNude() then
      room:addTableMark(player, "miniex__xingbi-round", 2)
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "#miniex__xingbi_active",
        prompt = "#miniex__xingbi-recast",
        cancelable = false,
      })
      if not (success and dat) then
        dat = {}
        dat.cards = { player:getCardIds("he")[1] }
      end
      room:recastCard(dat.cards, player, xingbi.name)
      return
    end
    if not table.contains(player:getTableMark("miniex__xingbi-round"), 3) and
      (not player:hasSkill("miniex__chizu", true) or not player.chained) then
      room:addTableMark(player, "miniex__xingbi-round", 3)
      room:handleAddLoseSkills(player, "miniex__chizu")
      if not player.chained then
        player:setChainState(true)
      end
    end
  end,
})

return xingbi
