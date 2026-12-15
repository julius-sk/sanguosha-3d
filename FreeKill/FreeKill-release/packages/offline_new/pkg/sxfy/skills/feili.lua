
local feili = fk.CreateSkill {
  name = "sxfy__feili",
}

Fk:loadTranslationTable{
  ["sxfy__feili"] = "诽离",
  [":sxfy__feili"] = "当你受到伤害时，你可以弃置两张牌或令〖谮构〗本轮失效，然后防止此伤害。",

  ["#sxfy__feili-invoke"] = "诽离：你可以弃置两张牌或令“谮构”本轮失效，防止此伤害",
  ["sxfy__feili_discard"] = "弃置两张牌",
  ["sxfy__feili_nullify"] = "令“谮构”本轮失效",
}

feili:addAuxActiveSkill("#sxfy__feili_active", {
  interaction = function(self, player)
    local choices = { "sxfy__feili_discard", "sxfy__feili_nullify" }
    if player:getMark("@@feili_zengou_nullified-round-noclear") > 0 then
      table.remove(choices, 2)
    end

    return UI.ComboBox { choices = choices, all_choices = { "sxfy__feili_discard", "sxfy__feili_nullify" } }
  end,
  card_num = function(self)
    return self.interaction.data == "sxfy__feili_discard" and 2 or 0
  end,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if self.interaction.data == "sxfy__feili_discard" then
      return #selected < 2 and not player:prohibitDiscard(to_select)
    end
  end,
})

feili:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(feili.name) and
      (player:getHandcardNum() > 1 or player:hasSkill("sxfy__zengou"))
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "#sxfy__feili_active",
      prompt = "#sxfy__feili-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    if #cards > 0 then
      room:throwCard(cards, feili.name, player, player)
    else
      room:invalidateSkill(player, "sxfy__zengou", "-round", feili.name)
    end
    data:preventDamage()
  end,
})

return feili
