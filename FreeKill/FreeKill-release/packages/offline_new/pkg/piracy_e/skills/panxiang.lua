
local panxiang = fk.CreateSkill {
  name = "ofl__panxiang",
  max_branches_use_time = {
    ["add"] = {
      [Player.HistoryGame] = 1,
    },
    ["minus"] = {
      [Player.HistoryGame] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["ofl__panxiang"] = "蹒襄",
  [":ofl__panxiang"] = "一名与你势力相同的角色造成或受到伤害时，你可以选择一项：1.令其交给你一张牌，此伤害+1；2.你弃置一张牌，此伤害-1"..
  "（每项限一次，当两项均选择后，此技能视为未发动过）。",

  ["#ofl__panxiang1-invoke"] = "蹒襄：%src 对 %dest 造成伤害，你可以选择一项",
  ["#ofl__panxiang2-invoke"] = "蹒襄：%dest 受到伤害，你可以选择一项",
  ["ofl__panxiang_add"] = "%dest交给你一张牌，伤害+1",
  ["ofl__panxiang_minus"] = "弃置一张牌，伤害-1",
  ["#ofl__panxiang-give"] = "蹒襄：请交给 %src 一张牌",
}

panxiang:addAuxActiveSkill("#ofl__panxiang_active", {
  min_card_num = 0,
  max_card_num = 1,
  target_num = 0,
  interaction = function (self, player)
    return UI.OptionBox { options = { "ofl__panxiang_add::"..self.who.id, "ofl__panxiang_minus" }, direct_send = true }
  end,
  card_filter = function (self, player, to_select, selected)
    if panxiang:withinBranchTimesLimit(player, "minus", Player.HistoryGame) then
      return #selected == 0 and not player:prohibitDiscard(to_select)
    end
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 0 then
      if panxiang:withinBranchTimesLimit(player, "add", Player.HistoryGame) then
        return { "ofl__panxiang_add::"..self.who.id }
      end
    else
      if panxiang:withinBranchTimesLimit(player, "minus", Player.HistoryGame) then
        return { "ofl__panxiang_minus" }
      end
    end
    return { }
  end,
})

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(panxiang.name) and target and target.kingdom == player.kingdom then
      if panxiang:withinBranchTimesLimit(player, "add", Player.HistoryGame) then
        return true
      end
      if panxiang:withinBranchTimesLimit(player, "minus", Player.HistoryGame) and not player:isNude() then
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local prompt
    if event == fk.DamageCaused then
      prompt = "#ofl__panxiang1-invoke:"..target.id..":"..data.to.id
    else
      prompt = "#ofl__panxiang2-invoke::"..target.id
    end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#ofl__panxiang_active",
      prompt = prompt,
      extra_data = {
        who = target,
      },
    })
    if success and dat then
      event:setCostData(self, { tos = { target }, cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "ofl__panxiang_targets", target)
    local cards = event:getCostData(self).cards
    if #cards > 0 then
      if panxiang:withinBranchTimesLimit(player, "add", Player.HistoryGame) then
        player:addSkillBranchUseHistory(panxiang.name, "minus", 1)
      else
        player:setSkillBranchUseHistory(panxiang.name, "add", 0, Player.HistoryGame)
      end
      room:throwCard(cards, panxiang.name, player, player)
      data:changeDamage(-1)
    else
      if panxiang:withinBranchTimesLimit(player, "minus", Player.HistoryGame) then
        player:addSkillBranchUseHistory(panxiang.name, "add", 1)
      else
        player:setSkillBranchUseHistory(panxiang.name, "minus", 0, Player.HistoryGame)
      end
      if target ~= player and not target:isNude() then
        local card = room:askToCards(target, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = panxiang.name,
          prompt = "#ofl__panxiang-give:"..player.id,
          cancelable = false,
        })
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, panxiang.name, nil, false, target)
      end
      data:changeDamage(1)
    end
  end,
}

panxiang:addEffect(fk.DamageCaused, spec)
panxiang:addEffect(fk.DamageInflicted, spec)

return panxiang
