local yaoming = fk.CreateSkill {
  name = "mini__yaoming",
}

Fk:loadTranslationTable{
  ["mini__yaoming"] = "邀名",
  [":mini__yaoming"] = "当你造成或受到伤害后，你可以选择一项：1.弃置手牌数不小于你的一名其他角色的一张手牌；"..
  "2.令手牌数不大于你的一名角色摸一张牌。",

  ["#mini__yaoming-choose"] = "邀名：弃置一名其他角色的一张手牌，或令一名角色摸一张牌",

  ["$mini__yaoming1"] = "看我如何以无用之力换己所需，哈哈哈！",
  ["$mini__yaoming2"] = "民不足食，何以养军？",
}

yaoming:addAuxActiveSkill("#mini__yaoming_active", {
  interaction = UI.ComboBox { choices = { "discard_card", "draw_card" }},
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    if #selected == 0 then
      if self.interaction.data == "discard_card" then
        return to_select:getHandcardNum() >= player:getHandcardNum() and to_select ~= player and not to_select:isKongcheng()
      else
        return to_select:getHandcardNum() <= player:getHandcardNum()
      end
    end
  end,
})

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__yaoming_active",
      prompt = "#mini__yaoming-choose",
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "discard_card" then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "h",
        skill_name = yaoming.name,
      })
      room:throwCard(id, yaoming.name, to, player)
    else
      to:drawCards(1, yaoming.name)
    end
  end,
}
yaoming:addEffect(fk.Damage, spec)
yaoming:addEffect(fk.Damaged, spec)

return yaoming
