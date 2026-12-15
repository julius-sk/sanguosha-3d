
local shenshi = fk.CreateSkill {
  name = "mobile__shenshi",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["mobile__shenshi"] = "审时",
  [":mobile__shenshi"] = "转换技，出牌阶段限一次，阳：你可以令任意名角色各将手牌摸至5-X张（X为所选角色数）；"..
  "阴：你可以弃置任意名角色各一张牌，然后对其中手牌数唯一最多的角色造成1点伤害。",

  ["#mobile__shenshi-yang"] = "审时：令任意名角色各将手牌摸至%arg张",
  ["#mobile__shenshi-yin"] = "审时：弃置任意名角色各一张牌，然后对其中手牌数唯一最多的角色造成1点伤害",
  ["#mobile__shenshi-discard"] = "审时：弃置 %dest 一张牌",

  ["$mobile__shenshi1"] = "荆襄之主为谁？皆于吾等一念！",
  ["$mobile__shenshi2"] = "弃刘投曹，以图吾等百世之利！",
}

shenshi:addEffect("active", {
  anim_type = "switch",
  prompt = function (self, player, selected_cards, selected_targets)
    if player:getSwitchSkillState(shenshi.name, false) == fk.SwitchYang then
      return "#mobile__shenshi-yang:::"..math.max(0, 5 - #selected_targets)
    else
      return "#mobile__shenshi-yin"
    end
  end,
  card_num = 0,
  min_target_num = 1,
  can_use = function (self, player)
    return player:usedSkillTimes(shenshi.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if player:getSwitchSkillState(shenshi.name, false) == fk.SwitchYang then
      return #selected < 5
    else
      return table.find(to_select:getCardIds("he"), function (id)
        return not player:prohibitDiscard(id)
      end)
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:sortByAction(effect.tos)
    if effect.switch_state == fk.SwitchYang then
      local n = 5 - #effect.tos
      for _, p in ipairs(effect.tos) do
        if not p.dead and n > p:getHandcardNum() then
          p:drawCards(n - p:getHandcardNum(), shenshi.name)
        end
      end
    else
      for _, p in ipairs(effect.tos) do
        if player.dead then return end
        if p == player then
          room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = shenshi.name,
            prompt = "#mobile__shenshi-discard::"..p.id,
            cancelable = false,
          })
        else
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = shenshi.name,
            prompt = "#mobile__shenshi-discard::"..p.id,
          })
          room:throwCard(id, shenshi.name, p, player)
        end
      end
      local to = table.find(effect.tos, function (p)
        return table.every(effect.tos, function (p2)
          return p == p2 or p:getHandcardNum() > p2:getHandcardNum()
        end)
      end)
      if to and not to.dead then
        room:damage {
          from = player,
          to = to,
          damage = 1,
          skillName = shenshi.name,
        }
      end
    end
  end,
})

return shenshi
