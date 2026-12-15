
local xingpan = fk.CreateSkill {
  name = "xingpan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["xingpan"] = "刑判",
  [":xingpan"] = "锁定技，出牌阶段开始时，你进行一次判定，若结果为：红色，敌方手牌数唯一最大的角色将一半数量的手牌交给你（向下取整）；"..
  "黑色，敌方体力值唯一最高的角色失去1点体力。",

  ["#xingpan-give"] = "刑判：请交给 %src %arg张手牌",
}

xingpan:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xingpan.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = xingpan.name,
      pattern = ".|.|^nocolor",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      if judge.card.color == Card.Red then
        local targets = table.filter(player:getEnemies(), function (p)
          return table.every(player:getEnemies(), function (q)
            return p:getHandcardNum() >= q:getHandcardNum()
          end)
        end)
        if #targets == 1 then
          room:doIndicate(player, targets)
          local to = targets[1]
          if to:getHandcardNum() > 1 then
            local n = to:getHandcardNum() // 2
            local cards = room:askToCards(to, {
              min_num = n,
              max_num = n,
              include_equip = false,
              skill_name = xingpan.name,
              prompt = "#xingpan-give:" .. player.id .. "::" .. n,
              cancelable = false,
            })
            room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, xingpan.name, nil, false, to)
          end
        end
      elseif judge.card.color == Card.Black then
        local targets = table.filter(player:getEnemies(), function (p)
          return table.every(player:getEnemies(), function (q)
            return p.hp >= q.hp
          end)
        end)
        if #targets == 1 then
          room:doIndicate(player, targets)
          room:loseHp(targets[1], 1, xingpan.name, player)
        end
      end
    end
  end,
})

return xingpan
