local pingcai = fk.CreateSkill {
  name = "wzzz__pingcai",
}

Fk:loadTranslationTable{
  ["wzzz__pingcai"] = "评才",
  [":wzzz__pingcai"] = "出牌阶段限一次，你可以展示一张手牌，若此牌为：<br>"..
  "<font color='red'>♦</font>，你对一名角色造成1点火焰伤害；<br>"..
  "<font color='red'>♥</font>，你令一名角色摸一张牌并回复1点体力；<br>"..
  "♠，你移动场上的一张装备牌；<br>"..
  "♣，你令至多三名角色横置。",

  ["#wzzz__pingcai"] = "评才：展示一张手牌，根据花色执行效果：<br>"..
  "<font color='red'>♦</font>对一名角色造成1点火焰伤害  <font color='red'>♥</font>令一名角色摸一张牌并回复1点体力<br>"..
  "♠移动场上一张装备牌  ♣令至多三名角色横置",
  ["#wzzz__pingcai-diamond"] = "评才：对一名角色造成1点火焰伤害",
  ["#wzzz__pingcai-heart"] = "评才：令一名角色摸一张牌并回复1点体力",
  ["#wzzz__pingcai-spade"] = "评才：移动场上一张装备牌",
  ["#wzzz__pingcai-club"] = "评才：令至多三名角色横置",

  ["$wzzz__pingcai1"] = "吾有众好友，分为卧龙、凤雏、水镜、元直。",
  ["$wzzz__pingcai2"] = "孔明能借天火之势。",
  ["$wzzz__pingcai3"] = "士元虑事环环相扣。",
  ["$wzzz__pingcai4"] = "德操深谙处世之道。",
  ["$wzzz__pingcai5"] = "元直侠客惩恶扬善。",
}

pingcai:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#wzzz__pingcai",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(pingcai.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local suit = Fk:getCardById(effect.cards[1]).suit
    player:showCards(effect.cards)
    room:delay(1500)
    if player.dead then return end
    if suit == Card.Diamond then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        skill_name = pingcai.name,
        prompt = "#wzzz__pingcai-diamond",
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = pingcai.name,
        damageType = fk.FireDamage,
      }
    elseif suit == Card.Heart then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        skill_name = pingcai.name,
        prompt = "#wzzz__pingcai-heart",
        cancelable = false,
      })[1]
      to:drawCards(1, pingcai.name)
      if not to.dead then
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = pingcai.name,
        }
      end
    elseif suit == Card.Spade then
      if #room:canMoveCardInBoard("e") > 0 then
        local tos = room:askToChooseToMoveCardInBoard(player, {
          prompt = "#wzzz__pingcai-spade",
          skill_name = pingcai.name,
          cancelable = false,
          flag = "e",
        })
        room:askToMoveCardInBoard(player, {
          target_one = tos[1],
          target_two = tos[2],
          skill_name = pingcai.name,
          flag = "e",
        })
      end
    elseif suit == Card.Club then
      local targets = table.filter(room.alive_players, function (p)
        return not p.chained
      end)
      if #targets > 0 then
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 3,
          targets = targets,
          skill_name = pingcai.name,
          prompt = "#wzzz__pingcai-club",
          cancelable = true,
        })
        if #tos > 0 then
          room:sortByAction(tos)
          for _, p in ipairs(tos) do
            if not p.dead and not p.chained then
              p:setChainState(true)
            end
          end
        end
      end
    end
  end,
})

return pingcai
