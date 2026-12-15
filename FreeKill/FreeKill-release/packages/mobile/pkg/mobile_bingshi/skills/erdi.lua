
local erdi = fk.CreateSkill {
  name = "erdi",
}

Fk:loadTranslationTable{
  ["erdi"] = "饵敌",
  [":erdi"] = "结束阶段，你可以选择一名手牌数大于你的角色，失去1点体力，摸一张牌，并与其同时选择是否弃置任意张牌。"..
  "然后若你弃置的牌数：大于其，你回复1点体力并对其造成1点伤害；小于其，你摸等同于其弃置的牌数张牌。",

  ["#erdi-choose"] = "饵敌：失去1点体力并摸一张牌，选择一名角色，与其同时弃置任意张牌，根据双方弃牌数执行效果",
  ["#erdi-discard"] = "饵敌：弃置任意张牌，根据双方弃牌数执行效果",

  ["$erdi1"] = "",
  ["$erdi2"] = "",
}

erdi:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(erdi.name) and player.phase == Player.Finish and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getHandcardNum() > player:getHandcardNum()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#erdi-choose",
      skill_name = erdi.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:loseHp(player, 1, erdi.name, player)
    if player.dead then return end
    player:drawCards(1, erdi.name)
    if player.dead or to.dead then return end
      local result = room:askToJointCards(player, {
        players = { player, to },
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = erdi.name,
        pattern = ".",
        prompt = "#erdi-discard",
        cancelable = true,
        will_throw = true,
      })
      local moves = {}
      for _, p in ipairs({ player, to }) do
        if #(result[p] or {}) > 0 then
          table.insert(moves, {
            ids = result[p],
            from = p,
            toArea = Card.DiscardPile,
            moveReason = fk.ReasonDiscard,
            proposer = p,
            skillName = erdi.name,
          })
        end
      end
      if #moves == 0 then return end
      room:moveCards(table.unpack(moves))
      local n1, n2 = #(result[player] or {}) , #(result[to] or {})
      if n1 > n2 then
        if not player.dead then
          room:recover{
            who = player,
            num = 1,
            recoverBy = player,
            skillName = erdi.name,
          }
        end
        if not to.dead then
          room:damage{
            from = player,
            to = to,
            damage = 1,
            skillName = erdi.name,
          }
        end
      elseif n1 < n2 then
        if not player.dead and n2 > 0 then
          player:drawCards(n2, erdi.name)
        end
      end
  end,
})

return erdi
