
local yuanhu = fk.CreateSkill {
  name = "mobile__yuanhu",
}

Fk:loadTranslationTable{
  ["mobile__yuanhu"] = "援护",
  [":mobile__yuanhu"] = "出牌阶段限一次，你可以将一张装备牌置入一名角色的装备区，根据副类别执行效果：<br>"..
  "武器牌，你弃置与其距离为1的一名角色区域里的一张牌；<br>" ..
  "防具牌，其摸一张牌；<br>坐骑牌，其回复1点体力；<br>宝物牌，你从牌堆中获得一张基本牌或锦囊牌，其从牌堆获得一张另一类型的牌。<br>"..
  "若其体力值或手牌数不大于你，你摸一张牌，且本回合结束阶段可以再次发动此技能。",

  ["#mobile__yuanhu"] = "援护：将一张装备牌置入一名角色的装备区，根据副类别执行效果",
  ["#mobile__yuanhu-choose"] = "援护：弃置与 %dest 距离1的一名角色区域内一张牌",

  ["$mobile__yuanhu1"] = "宝剑刃自利，逢主绽其芒！",
  ["$mobile__yuanhu2"] = "主公速着袍铠，吾等趁机突围！",
  ["$mobile__yuanhu3"] = "此千里之驹，可解主公之困！",
}

yuanhu:addEffect("active", {
  mute = true,
  prompt = "#mobile__yuanhu",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) < 1
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeEquip
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 1 and to_select:canMoveCardIntoEquip(selected_cards[1], false)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local subtype = Fk:getCardById(effect.cards[1]).sub_type
    if subtype <= 4 then
      player:broadcastSkillInvoke(yuanhu.name, subtype - 2)
    else
      player:broadcastSkillInvoke(yuanhu.name, 3)
    end
    room:notifySkillInvoked(player, yuanhu.name, "support")
    room:moveCardIntoEquip(target, effect.cards, yuanhu.name, false, player)
    if subtype == Card.SubtypeWeapon then
      if not player.dead then
        local targets = table.filter(room:getOtherPlayers(target, false), function(p)
          return target:distanceTo(p) == 1 and not p:isAllNude()
        end)
        if #targets > 0 then
          local to = room:askToChoosePlayers(player, {
            targets = targets,
            min_num = 1,
            max_num = 1,
            prompt = "#mobile__yuanhu-choose::" .. target.id,
            skill_name = yuanhu.name,
            cancelable = false,
          })[1]
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "hej",
            skill_name = yuanhu.name,
          })
          room:throwCard(id, yuanhu.name, to, player)
        end
      end
    elseif subtype == Card.SubtypeArmor then
      if not target.dead then
        target:drawCards(1, yuanhu.name)
      end
    elseif subtype == Card.SubtypeOffensiveRide or subtype == Card.SubtypeDefensiveRide then
      if not target.dead then
        room:recover{
          who = target,
          num = 1,
          recoverBy = player,
          skillName = yuanhu.name,
        }
      end
    elseif subtype == Card.SubtypeTreasure then
      if not player.dead then
        local card = room:getCardsFromPileByRule(".|.|.|.|.|^equip")
        if #card > 0 then
          local type = Fk:getCardById(card[1]).type == Card.TypeBasic and "trick" or "basic"
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, yuanhu.name, nil, false, player)
          if not target.dead then
            card = room:getCardsFromPileByRule(".|.|.|.|.|"..type)
            if #card > 0 then
              room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonJustMove, yuanhu.name, nil, false, player)
            end
          end
        end
      end
    end
    if player.dead then return end
    if target.hp <= player.hp or target:getHandcardNum() <= player:getHandcardNum() then
      room:setPlayerMark(player, "mobile__yuanhu-turn", 1)
      player:drawCards(1, yuanhu.name)
    end
  end,
})

yuanhu:addEffect(fk.EventPhaseStart, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuanhu.name) and player.phase == Player.Finish and
      player:getMark("mobile__yuanhu-turn") > 0 and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = yuanhu.name,
      prompt = "#mobile__yuanhu",
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local skill = Fk.skills[yuanhu.name]
    skill:onUse(player.room, {
      from = player,
      tos = event:getCostData(self).tos,
      cards = event:getCostData(self).cards,
    })
  end,
})

return yuanhu
