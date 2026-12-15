local kannan = fk.CreateSkill {
  name = "mini__kannan",
}

Fk:loadTranslationTable{
  ["mini__kannan"] = "戡难",
  [":mini__kannan"] = "出牌阶段，你可以与一名你于此阶段内未以此法选择过的角色拼点。若你赢，你使用的下一张【杀】伤害值基数+1；"..
  "若其赢，其使用的下一张【杀】的伤害值基数+1（至多+5）。",

  ["@mini__kannan"] = "戡难",

  ["$mini__kannan1"] = "愿穷涓埃之力，无肆问鼎之奸！",
  ["$mini__kannan2"] = "此皆汉臣之责，无图戡复之勋！",
}

kannan:addEffect("active", {
  anim_type = "control",
  prompt = "#kannan",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:canPindian(to_select) and
      not table.contains(player:getTableMark("mini__kannan-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "mini__kannan-phase", target.id)
    local pindian = player:pindian({target}, kannan.name)
    if pindian.results[target].winner == player then
      if not player.dead and player:getMark("@mini__kannan") < 5 then
        room:addPlayerMark(player, "@mini__kannan", 1)
      end
    elseif pindian.results[target].winner == target then
      if not target.dead and target:getMark("@mini__kannan") < 5 then
        room:addPlayerMark(target, "@mini__kannan", 1)
      end
    end
  end,
})

kannan:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@mini__kannan") > 0 and data.card.trueName == "slash"
  end,
  on_refresh = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getMark("@mini__kannan")
    player.room:setPlayerMark(player, "@mini__kannan", 0)
  end,
})

return kannan
