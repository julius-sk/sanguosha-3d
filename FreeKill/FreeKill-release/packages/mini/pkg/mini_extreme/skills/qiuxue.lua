
local qiuxue = fk.CreateSkill {
  name = "mini__qiuxue",
  related_skills = { "miaoji" },
}

Fk:loadTranslationTable{
  ["mini__qiuxue"] = "遒学",
  [":mini__qiuxue"] = "你每回合首次因弃置失去牌时，你获得2点<a href='mini_moulue'>谋略值</a>；"..
  "每回合限一次，你使用锦囊牌结算后，你可以弃置一张【杀】获得1点谋略值，或消耗2点谋略值视为使用一张无次数限制的【杀】。",

  ["#mini__qiuxue-invoke"] = "遒学：你可以弃置一张【杀】获得1点谋略值，或消耗2点谋略值视为使用一张【杀】",
  ["mini__qiuxue_discard"] = "弃置一张【杀】，获得1点谋略值",
  ["mini__qiuxue_slash"] = "消耗2点谋略值，视为使用一张【杀】",

  ["$mini__qiuxue1"] = "",
  ["$mini__qiuxue2"] = "",
}

local miniUtil = require "packages.mini.mini_util"

qiuxue:addAuxActiveSkill("#mini__qiuxue_active", {
  interaction = function (self, player)
    local all_choices = { "mini__qiuxue_discard", "mini__qiuxue_slash" }
    local choices = table.simpleClone(all_choices)
    if player:getMark("@mini_moulue") < 2 then
      table.remove(choices, 2)
    end
    if player:isKongcheng() then
      table.remove(choices, 1)
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  min_card_num = 0,
  max_card_num = 1,
  min_target_num = 0,
  card_filter = function (self, player, to_select, selected)
    if self.interaction.data == "mini__qiuxue_discard" then
      return #selected == 0 and not player:prohibitDiscard(to_select) and Fk:getCardById(to_select).trueName == "slash"
    else
      return false
    end
  end,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    if self.interaction.data == "mini__qiuxue_discard" then
      return false
    else
      local c = Fk:cloneCard("slash")
      c.skillName = "mini__qiuxue"
      return c:getSkill(player):targetFilter(player, to_select, selected, {}, c, { bypass_times = true })
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data == "mini__qiuxue_discard" then
      return #selected == 0 and #selected_cards == 1
    else
      local c = Fk:cloneCard("slash")
      c.skillName = qiuxue.name
      return #selected_cards == 0 and c:getSkill(player):feasible(player, selected, {})
    end
  end,
})

qiuxue:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qiuxue.name) and
      data.card.type == Card.TypeTrick and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
      (not player:isKongcheng() or player:getMark("@mini_moulue") > 1)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__qiuxue_active",
      prompt = "#mini__qiuxue-invoke",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards, choice = dat.interaction })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    if #dat.cards > 0 then
      room:throwCard(dat.cards, qiuxue.name, player, player)
      miniUtil.handleMoulue(player, 1)
    else
      miniUtil.handleMoulue(player, -2)
      room:useVirtualCard("slash", {}, player, dat.tos, qiuxue.name, true)
    end
  end,
})

qiuxue:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(qiuxue.name) and player:getMark("@mini_moulue") < 5 and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason == fk.ReasonDiscard then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    miniUtil.handleMoulue(player, 2)
  end,
})

return qiuxue
