local jishi = fk.CreateSkill {
  name = "impasse_jishi",
}

Fk:loadTranslationTable {
  ["impasse_jishi"] = "济世",
  [":impasse_jishi"] = "准备阶段，若你的手牌数不大于X（X为你的体力值，暴走：X为存活角色数与你的体力上限之和），你可以获得其他角色各一张手牌，若其无手牌则失去1点体力（暴走：失去2点体力）。",
}

jishi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (target == player and player:hasSkill(jishi.name) and player.phase == Player.Start) then
      return
    end

    local frantic = player:getMark("impasse_frantic") > 0
    local x = player.hp
    if frantic then x = #player.room.alive_players + player.maxHp end
    return #player:getCardIds("h") <= x
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local frantic = player:getMark("impasse_frantic") > 0

    for _, p in ipairs(room:getOtherPlayers(player)) do
      if player.dead then break end
      if not p.dead then
        if p:isKongcheng() then
          room:loseHp(p, frantic and 2 or 1, jishi.name)
        else
          local c = room:askToChooseCard(player, {
            target = p,
            flag = "h",
            skill_name = jishi.name,
          })
          room:obtainCard(player, c, false, fk.ReasonPrey, player, jishi.name)
        end
      end
    end
  end,
})

return jishi
