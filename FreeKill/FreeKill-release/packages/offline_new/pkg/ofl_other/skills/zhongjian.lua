local zhongjian = fk.CreateSkill {
  name = "ofl__zhongjian",
}

Fk:loadTranslationTable{
  ["ofl__zhongjian"] = "忠鉴",
  [":ofl__zhongjian"] = "出牌阶段限一次，你可以展示一张手牌，并展示一名其他角色至多三张手牌。"..
  "若其展示的牌中，对比你展示的牌：每有一张颜色相同，你摸一张牌；每有一张点数相同，你对其造成1点伤害；"..
  "每有一张花色点数均不同，你弃置一张手牌。",

  ["#ofl__zhongjian"] = "忠鉴：展示至多%arg张手牌，并展示一名角色至多%arg2张手牌",
  ["#ofl__zhongjian-show"] = "忠鉴：展示 %dest 至多%arg张手牌",

  ["$ofl__zhongjian1"] = "浊世风云变幻，当以明眸洞察。",
  ["$ofl__zhongjian2"] = "心中自有明镜，可鉴奸佞忠良。",
}

zhongjian:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#ofl__zhongjian:::"..(1 + player:getMark("@@ofl__caishi_1-turn"))..":"..(3 + player:getMark("@@ofl__caishi_2-turn"))
  end,
  min_card_num = 1,
  max_card_num = function (self, player)
    return 1 + player:getMark("@@ofl__caishi_1-turn")
  end,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhongjian.name, Player.HistoryPhase) == 0 and
      player:getMark("@@ofl__caishi_3-turn") == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 1 + player:getMark("@@ofl__caishi_1-turn") and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and
      #selected_cards > 0 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    player:showCards(effect.cards)
    if player.dead or target.dead or target:isKongcheng() then return end
    local n = 3 + player:getMark("@@ofl__caishi_2-turn")
    local cards = room:askToChooseCards(player, {
      target = target,
      min = 1,
      max = n,
      flag = "h",
      skill_name = zhongjian.name,
      prompt = "#ofl__zhongjian-show::"..target.id..":"..n,
    })
    target:showCards(cards)
    local n1, n2, n3 = 0, 0, 0
    for _, id in ipairs(cards) do
      if table.find(effect.cards, function (id2)
        return Fk:getCardById(id):compareColorWith(Fk:getCardById(id2))
      end) then
        n1 = n1 + 1
      end
      if table.find(effect.cards, function (id2)
        return Fk:getCardById(id):compareNumberWith(Fk:getCardById(id2))
      end) then
        n2 = n2 + 1
      end
      if
        table.every(effect.cards, function (id2)
          return Fk:getCardById(id):compareNumberWith(Fk:getCardById(id2), true)
        end) and
        table.every(effect.cards, function (id2)
          return Fk:getCardById(id):compareSuitWith(Fk:getCardById(id2), true)
        end)
      then
        n3 = n3 + 1
      end
    end
    if n1 > 0 and not player.dead then
      player:drawCards(n1, zhongjian.name)
    end
    if n2 > 0 and not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = n2,
        skillName = zhongjian.name,
      }
    end
    if n3 > 0 and not player.dead then
      room:askToDiscard(player, {
        min_num = n3,
        max_num = n3,
        include_equip = false,
        skill_name = zhongjian.name,
        cancelable = false,
      })
    end
  end,
})

return zhongjian
