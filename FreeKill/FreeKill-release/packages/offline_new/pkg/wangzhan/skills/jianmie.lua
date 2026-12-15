
local jianmie = fk.CreateSkill{
  name = "wzzz__jianmie",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__jianmie"] = "翦灭",
  [":wzzz__jianmie"] = "限定技，出牌阶段，你可以令一名其他角色选择一种颜色，然后你选择一种颜色，"..
  "你与其展示所有手牌并弃置各自选择颜色的全部手牌，然后弃置牌较多的角色视为对另一名角色使用一张【决斗】。",

  ["#wzzz__jianmie"] = "翦灭：与一名角色依次选择一种颜色的手牌弃置，弃牌数多的角色视为对对方使用【决斗】",
  ["#wzzz__jianmie-choice"] = "翦灭：选择一种颜色的手牌弃置，弃牌多的角色视为对对方使用【决斗】！",

  ["$wzzz__jianmie1"] = "天地虽大，却容不下你和我！",
  ["$wzzz__jianmie2"] = "天为誓，地为证，不至黄泉，绝不复见！",
}

jianmie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wzzz__jianmie",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(jianmie.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice1 = room:askToChoice(target, {
      skill_name = jianmie.name,
      prompt = "#wzzz__jianmie-choice",
      choices = { "red", "black" },
    })
    room:sendLog{
      type = "#Choice",
      from = target.id,
      arg = choice1,
      toast = true,
    }
    local choice2 = room:askToChoice(player, {
      skill_name = jianmie.name,
      prompt = "#wzzz__jianmie-choice",
      choices = { "red", "black" },
    })
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = choice2,
      toast = true,
    }
    player:showCards(player:getCardIds("h"))
    local cards2 = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getColorString() == choice2 and
        not player:prohibitDiscard(id)
    end)
    if #cards2 > 0 then
      room:throwCard(cards2, jianmie.name, player, player)
    end
    target:showCards(target:getCardIds("h"))
    local cards1 = table.filter(target:getCardIds("h"), function (id)
      return Fk:getCardById(id):getColorString() == choice1 and
        not target:prohibitDiscard(id)
    end)
    if #cards1 > 0 then
      room:throwCard(cards1, jianmie.name, target, target)
    end
    local src, to = player, player
    if #cards1 > #cards2 then
      src, to = target, player
    elseif #cards1 < #cards2 then
      src, to = player, target
    end
    if src ~= to and not to.dead then
      room:useVirtualCard("duel", nil, src, to, jianmie.name)
    end
  end,
})

return jianmie
