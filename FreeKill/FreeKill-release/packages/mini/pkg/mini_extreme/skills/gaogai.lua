
local gaogai = fk.CreateSkill{
  name = "mini__gaogai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__gaogai"] = "高概",
  [":mini__gaogai"] = "锁定技，你的回合内限两次，同阵营角色失去一种颜色最后的手牌时，你令其将手牌摸至等同于你的体力上限的张数。"..
  "然后若其场上有“天”标记且此牌颜色与“天”记录颜色相同，你摸两张牌。",

  ["$mini__gaogai1"] = "",
  ["$mini__gaogai2"] = "",
}

gaogai:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(gaogai.name) and player.room:getCurrent() == player and
      player:usedSkillTimes(gaogai.name, Player.HistoryTurn) < 2 then
      for _, move in ipairs(data) do
        if move.from and not move.from.dead and move.from:isFriend(player) then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand and
              info.beforeCard.color ~= Card.NoColor and
              not table.find(move.from:getCardIds("h"), function (id)
                return Fk:getCardById(id).color == info.beforeCard.color
              end) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to, color
    for _, move in ipairs(data) do
      if move.from and not move.from.dead then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand and
            info.beforeCard.color ~= Card.NoColor and
            not table.find(move.from:getCardIds("h"), function (id)
              return Fk:getCardById(id).color == info.beforeCard.color
            end) then
            to = move.from
            color = info.beforeCard:getColorString()
            break
          end
        end
        if to and color then
          break
        end
      end
    end
    room:doIndicate(player, { to })
    if to:getHandcardNum() < player.maxHp then
      to:drawCards(player.maxHp - to:getHandcardNum(), gaogai.name)
    end
    if not player.dead and to:getMark("@mini__luntian") == color then
      player:drawCards(2, gaogai.name)
    end
  end,
})

return gaogai
