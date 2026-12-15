local qiumu = fk.CreateSkill({
  name = "qiumu",
  tags = { Skill.Compulsory },
  dynamic_desc = function(self, player, lang)
    if player:getMark("qiumu") > 0 then
      return "qiumu_inner"
    end
  end,
})

Fk:loadTranslationTable{
  ["qiumu"] = "秋暮",
  [":qiumu"] = "锁定技，本回合成为过你的红色牌目标的角色进入濒死状态时，你将〖春晖〗〖夏晟〗〖秋暮〗描述中的“红色”改为“黑色”，"..
  "若描述变化，你获得其所有黑色手牌。",

  [":qiumu_inner"] = "锁定技，本回合成为过你的黑色牌目标的角色进入濒死状态时，你将〖春晖〗〖夏晟〗〖秋暮〗描述中的“黑色”改为“黑色”，"..
  "若描述变化，你获得其所有黑色手牌。",
  ["@@qiumu-turn"] = "秋暮",

  ["$qiumu1"] = "断井残垣，良辰美景奈何天。",
  ["$qiumu2"] = "朝飞暮卷，顾盼只道韶光贱。",
}

qiumu:addEffect(fk.TargetConfirming, {
  mute = true,
  priority = 9.94,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return data.from == player and player:hasSkill(qiumu.name) and player.room:getCurrent() and
      not data.cancelled and not data.to.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addTableMarkIfNeed(player, "qiumu-turn", data.to)
    if data.card.color == Card.Red then
      room:addTableMarkIfNeed(player, "qiumu_red-turn", data.to)
      if player:getMark(qiumu.name) == 0 then
        room:setPlayerMark(data.to, "@@qiumu-turn", 1)
      end
    elseif data.card.color == Card.Black then
      room:addTableMarkIfNeed(player, "qiumu_black-turn", data.to)
      if player:getMark(qiumu.name) > 0 then
        room:setPlayerMark(data.to, "@@qiumu-turn", 1)
      end
    end
  end,
})

qiumu:addEffect(fk.EnterDying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiumu.name) and table.contains(player:getTableMark("qiumu-turn"), target)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    --莫名其妙的空发，不知道有啥用
    if player:getMark("qiumu") ~= 0 or not table.contains(player:getTableMark("qiumu_red-turn"), target) then return end
    local all_skills = { "chunhui", "xiasheng", "qiumu" }
    local skills = table.filter(all_skills, function(name)
      return player:hasSkill(name, true) and player:getMark(name) == 0
    end)
    if #skills > 0 then
      local choice = room:askToChoice(player, {
        choices = skills,
        all_choices = all_skills,
        skill_name = qiumu.name,
      })
      room:setPlayerMark(player, choice, 1)
      --这里选秋暮的话，会切换所有角色的秋暮标记状态，不知道有啥用
      if choice == qiumu.name then
        for _, p in ipairs(room.alive_players) do
          local x = 1
          if table.every(room.alive_players, function(p1)
            if p1:getMark(qiumu.name) == 0 then
              return not table.contains(p1:getTableMark("qiumu_red-turn"), p)
            else
              return not table.contains(p1:getTableMark("qiumu_black-turn"), p)
            end
          end) then
            x = 0
          end
          room:setPlayerMark(p, "@@qiumu-turn", x)
        end
      end
      local cards = table.filter(target:getCardIds("h"), function(id)
        return Fk:getCardById(id).color == Card.Black
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, qiumu.name, nil, false, player)
      end
    end
  end,
})

qiumu:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, qiumu.name, 0)
end)

return qiumu
