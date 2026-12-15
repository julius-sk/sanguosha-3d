
local shenwei = fk.CreateSkill{
  name = "ofl__shenwei",
}

Fk:loadTranslationTable {
  ["ofl__shenwei"] = "神威",
  [":ofl__shenwei"] = "出牌阶段开始时，你可以失去任意点体力（至多为4），然后令等量名角色依次弃置两张手牌，若其未弃置【闪】，你翻面并获得其一张牌。",

  ["#ofl__shenwei-choose"] = "神威：失去至多4点体力，令等量角色依次弃置两张手牌",
  ["#ofl__shenwei-discard"] = "神威：弃置两张手牌，若未弃置【闪】，%src 翻面并获得你一张牌",
  ["#ofl__shenwei-prey"] = "神威：获得 %dest 一张牌",
}

shenwei:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shenwei.name) and player.phase == Player.Play and
      player.hp > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 4,
      prompt = "#ofl__shenwei-choose",
      skill_name = shenwei.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = event:getCostData(self).tos or {}
    room:loseHp(player, #tos, shenwei.name)
    for _, p in ipairs(tos) do
      if not p.dead then
        local cards = room:askToDiscard(p, {
          min_num = 2,
          max_num = 2,
          include_equip = false,
          skill_name = shenwei.name,
          prompt = "#ofl__shenwei-discard:"..player.id,
          cancelable = false,
        })
        if not player.dead and
          not table.find(cards, function (id)
            return Fk:getCardById(id).trueName == "jink"
          end) then
          player:turnOver()
          if not player.dead and not p:isNude() then
            local card = room:askToChooseCard(player, {
              target = p,
              flag = "he",
              skill_name = shenwei.name,
              prompt = "#ofl__shenwei-prey::"..p.id,
            })
            room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonPrey, shenwei.name, nil, false, player)
          end
        end
      end
    end
  end,
})

return shenwei