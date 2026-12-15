local dilu = fk.CreateSkill {
  name = "horse__dilu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__dilu"] = "滴露",
  [":horse__dilu"] = "锁定技，你与其他角色互相计算距离各+1；当你不因使用失去牌后，你可以视为使用一张不计次数的基本牌。",

  ["#horse__dilu-use"] = "滴露：你可以视为使用一张不计次数的基本牌",
}

dilu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(dilu.name) and
      #player:getViewAsCardNames(dilu.name, Fk:getAllCardNames("b"), nil, nil, { bypass_times = true }) > 0 then
      for _, move in ipairs(data) do
        if move.from == player and move.moveReason ~= fk.ReasonUse then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:askToUseVirtualCard(player, {
      name = Fk:getAllCardNames("b"),
      skill_name = dilu.name,
      prompt = "#horse__dilu-use",
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      cancelable = true,
    })
  end,
})

dilu:addEffect("distance", {
  correct_func = function(self, from, to)
    local n = 0
    if from:hasSkill(dilu.name) then
      n = n + 1
    end
    if to:hasSkill(dilu.name) then
      n = n + 1
    end
    return n
  end,
})

return dilu
