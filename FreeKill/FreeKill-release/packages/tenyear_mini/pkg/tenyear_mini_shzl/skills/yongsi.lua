
local yongsi = fk.CreateSkill {
  name = "ty_m__yongsi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ty_m__yongsi"] = "庸肆",
  [":ty_m__yongsi"] = "锁定技，摸牌阶段，你多摸X张牌（X为存活势力数）；弃牌阶段，若你本回合：1.没有造成伤害，将手牌摸至体力上限；"..
  "2.造成伤害数超过1点，本回合手牌上限改为体力上限。",

  ["$ty_m__yongsi1"] = "天下，即将尽归吾袁公路！",
  ["$ty_m__yongsi2"] = "朕今日雄踞淮南，明日便可一匡天下。",
}

yongsi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    data.n = data.n + #kingdoms
  end,
})
yongsi:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(yongsi.name) and player.phase == Player.Discard then
      local n = 0
      player.room.logic:getActualDamageEvents(1, function(e)
        if e.data.from == player then
          n = n + e.data.damage
        end
      end)
      if (n == 0 and player:getHandcardNum() < player.maxHp) or n > 1 then
        event:setCostData(self, { extra_data = n })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).extra_data
    if n == 0 and player:getHandcardNum() < player.maxHp then
      player:drawCards(player.maxHp - player:getHandcardNum(), yongsi.name)
    elseif n > 1 then
      room:setPlayerMark(player, "ty_m__yongsi-turn", 1)
    end
  end,
})

yongsi:addEffect("maxcards", {
  fixed_func = function (self, player)
    if player:getMark("ty_m__yongsi-turn") ~= 0 then
      return player.maxHp
    end
  end,
})

return yongsi
