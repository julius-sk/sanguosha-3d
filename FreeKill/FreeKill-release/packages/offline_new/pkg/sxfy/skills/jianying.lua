
local jianying = fk.CreateSkill {
  name = "sxfy__jianying",
}

Fk:loadTranslationTable{
  ["sxfy__jianying"] = "渐营",
  [":sxfy__jianying"] = "出牌阶段开始时，你可以移动场上一张牌；每回合限一次，当你于本阶段使用牌时，若此牌点数或花色与之相同的牌，你摸一张牌。",

  ["#sxfy__jianying-invoke"] = "渐营：你可以移动场上一张牌，此阶段使用相同花色或点数的牌时摸一张牌",
  ["@sxfy__jianying-phase"] = "渐营",
}

jianying:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jianying.name) and player.phase == Player.Play and
      #player.room:canMoveCardInBoard("ej") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChooseToMoveCardInBoard(player, {
      skill_name = jianying.name,
      prompt = "#sxfy__jianying-invoke",
      skip = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    ---@type ServerPlayer[]
    local tos = event:getCostData(self).tos
    local info = room:askToMoveCardInBoard(player, {
      target_one = tos[1],
      target_two = tos[2],
      skill_name = jianying.name,
    })
    if info and info.card then
      room:setPlayerMark(player, "@sxfy__jianying-phase", { info.card:getSuitString(true), info.card.number })
    end
  end,
})

jianying:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player then
      if data.card:getSuitString(true) ~= "nosuit" and
        data.card:getSuitString(true) == player:getTableMark("@sxfy__jianying-phase")[1] then
        return true
      end
      if data.card.number ~= 0 and
        data.card.number == player:getTableMark("@sxfy__jianying-phase")[2] then
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@sxfy__jianying-phase", 0)
    return true
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, jianying.name)
  end,
})

return jianying
