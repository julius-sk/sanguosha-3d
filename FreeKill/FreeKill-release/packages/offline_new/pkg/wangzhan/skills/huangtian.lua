
local huangtian = fk.CreateSkill {
  name = "wzzz__huangtian",
  tags = { Skill.Lord },
  attached_skill_name = "wzzz__huangtian_active&",
}

Fk:loadTranslationTable {
  ["wzzz__huangtian"] = "黄天",
  [":wzzz__huangtian"] = "主公技，其他群势力角色出牌阶段限一次，其可以交给你一张【闪】或【闪电】或♠手牌并展示之；"..
  "每回合限一次，其他群势力角色使用或打出【闪】后，你可以获得之。",

  ["$wzzz__huangtian1"] = "黄衣遍黄土，黄巾应黄天！",
  ["$wzzz__huangtian2"] = "着黄衣者，皆是黄天子民！",
}

huangtian:addAcquireEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    if p.kingdom == "qun" then
      room:handleAddLoseSkills(p, "wzzz__huangtian_active&", nil, false, true)
    else
      room:handleAddLoseSkills(p, "-wzzz__huangtian_active&", nil, false, true)
    end
  end
end)

huangtian:addEffect(fk.AfterPropertyChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player.kingdom == "qun" and table.find(room.alive_players, function (p)
      return p ~= player and p:hasSkill(huangtian.name, true)
    end) then
      room:handleAddLoseSkills(player, huangtian.attached_skill_name, nil, false, true)
    else
      room:handleAddLoseSkills(player, "-" .. huangtian.attached_skill_name, nil, false, true)
    end
  end,
})

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huangtian.name) and target ~= player and
      data.card.name == "jink" and target.kingdom == "qun" and
      player.room:getCardArea(data.card) == Card.Processing and
      player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, huangtian.name)
  end,
}
huangtian:addEffect(fk.CardUseFinished, spec)
huangtian:addEffect(fk.CardRespondFinished, spec)

return huangtian
