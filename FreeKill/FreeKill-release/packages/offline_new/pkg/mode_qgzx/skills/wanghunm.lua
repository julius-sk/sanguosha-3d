
local wanghunm = fk.CreateSkill {
  name = "wanghunm",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wanghunm"] = "忘魂",
  [":wanghunm"] = "锁定技，你死亡时，你令随机两名敌方角色各失去一个不为觉醒技的技能，然后将两张<a href=':soul_return'>【回魂】</a>从游戏外加入牌堆。",

  ["$wanghunm"] = "忘情断爱，心魂可结。",
}

wanghunm:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wanghunm.name, false, true) and
      #player:getEnemies() > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(player:getEnemies(), function (p)
      return table.find(p:getSkillNameList(), function (s)
        return not Fk.skills[s]:hasTag(Skill.Wake)
      end) ~= nil
    end)
    if #targets == 0 then return end
    targets = room:tableRandomPick(targets, 2)
    room:doIndicate(player, targets)
    for _, p in ipairs(targets) do
      local skills = table.filter(p:getSkillNameList(), function (s)
        return not Fk.skills[s]:hasTag(Skill.Wake)
      end)
      local skill = room:tableRandomPick(skills)
      room:addTableMarkIfNeed(p, wanghunm.name, skill)
      room:handleAddLoseSkills(p, "-"..skill)
    end
    local cards = {}
    for _ = 1, 2 do
      table.insert(cards, room:printCard("soul_return").id)
    end
    local positions = {}
    for _ = 1, #cards do
      table.insert(positions, room:random(1 + #room.draw_pile))
    end
    table.sort(positions, function (a, b)
      return a > b
    end)
    local moves = {}
    for i = 1, #cards do
      table.insert(moves, {
        ids = { cards[i] },
        toArea = Card.DrawPile,
        moveReason = fk.ReasonJustMove,
        skillName = wanghunm.name,
        moveVisible = true,
        drawPilePosition = positions[i],
      })
    end
    room:moveCards(table.unpack(moves))
  end,
})

return wanghunm
