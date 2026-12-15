
local songyan = fk.CreateSkill {
  name = "songyan",
}

Fk:loadTranslationTable {
  ["songyan"] = "耸言",
  [":songyan"] = "准备阶段，或当你受到伤害后，你可以视为使用一张【无中生有】，此牌结算过程中，"..
  "本轮因弃置失去过牌的角色可以将一张与其本轮弃置牌颜色相同的牌当【无懈可击】使用。",

  ["#songyan-invoke"] = "耸言：你可以视为使用一张【无中生有】",

  ["$songyan1"] = "",
  ["$songyan2"] = "",
}

local spec = {
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = songyan.name,
      prompt = "#songyan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers(false)) do
      room:handleAddLoseSkills(p, "songyan_viewas&", nil, false, true)
    end
    room:useVirtualCard("ex_nihilo", nil, player, player, songyan.name)
    for _, p in ipairs(room.players) do
      room:handleAddLoseSkills(p, "-songyan_viewas&", nil, false, true)
    end
  end,
}

songyan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(songyan.name) and player.phase == Player.Start and
      player:canUse(Fk:cloneCard("ex_nihilo", nil, nil, songyan.name))
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

songyan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(songyan.name) and
      player:canUse(Fk:cloneCard("ex_nihilo", nil, nil, songyan.name))
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return songyan
