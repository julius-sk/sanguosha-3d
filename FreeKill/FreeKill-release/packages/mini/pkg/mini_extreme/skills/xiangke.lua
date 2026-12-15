local xiangke = fk.CreateSkill {
  name = "miniex__xiangke",
}

Fk:loadTranslationTable{
  ["miniex__xiangke"] = "飨恪",
  [":miniex__xiangke"] = "当你装备区里的牌数变化后，你可以将手牌调整至X张，然后可以对一名体力值为X的角色造成1点火焰伤害（X为你装备区里的牌数）。",

  ["#miniex__xiangke-invoke"] = "飨恪：你可以将手牌调整至%arg张，然后可以对一名体力值为%arg的角色造成1点火焰伤害",
  ["#miniex__xiangke-choose"] = "飨恪：你可以对一名体力值为%arg的角色造成1点火焰伤害",

  ["$miniex__xiangke1"] = "",
  ["$miniex__xiangke2"] = "",
}

xiangke:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiangke.name) then
      local n = #player:getCardIds("e")
      for _, move in ipairs(data) do
        for _, info in ipairs(move.moveInfo) do
          if move.from == player and info.fromArea == Card.PlayerEquip then
            n = n + 1
          elseif move.to == player and move.toArea == Card.PlayerEquip then
            n = n - 1
          end
        end
      end
      return #player:getCardIds("e") ~= n
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = xiangke.name,
      prompt = "#miniex__xiangke-invoke:::"..#player:getCardIds("e"),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = #player:getCardIds("e")
    local n = player:getHandcardNum() - num
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = xiangke.name,
        cancelable = false,
      })
    elseif n < 0 then
      player:drawCards(-n, xiangke.name)
    end
    if player.dead then return end
    local targets = table.filter(room.alive_players, function (p)
      return p.hp == num
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#miniex__xiangke-choose:::"..num,
      skill_name = xiangke.name,
      cancelable = true,
    })
    if #to > 0 then
      room:damage{
        from = player,
        to = to[1],
        damage = 1,
        damageType = fk.FireDamage,
        skillName = xiangke.name,
      }
    end
  end,
})

return xiangke
