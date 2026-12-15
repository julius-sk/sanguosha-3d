local wd__bohu = fk.CreateSkill {
  name = "wd__bohu"
}

Fk:loadTranslationTable{
  ['wd__bohu'] = '搏虎',
  ['@wd__bohu-turn'] = '搏虎',
  ['#wd__bohu-choose'] = '搏虎：你可以令一至两名其他角色各将%arg张手牌交给你，然后交还等量的牌',
  ['wd__bohu1'] = '失去任意点体力，你至其他角色距离-X',
  ['wd__bohu2'] = '你使用【杀】伤害基数值改为X',
  ['wd__bohu3'] = '弃牌阶段，令一至两名其他角色各将X张手牌交给你，然后交还等量牌',
  ['#wd__bohu-choice'] = '搏虎：选择一项本回合获得的效果（X为你已损失的体力值）',
  ['#wd__bohu1-choice'] = '搏虎：你可以失去任意点体力',
  ['#wd__bohu-give'] = '搏虎：选择%arg张牌交给 %dest',
  [':wd__bohu'] = '准备阶段，你可以选择一项：<br>1.失去任意点体力，然后你至其他角色的距离-X直到回合结束；<br>2.你使用【杀】伤害基数值改为X直到回合结束。（X为你已损失的体力值）',
}

wd__bohu:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player)
    if target == player and player:hasSkill(wd__bohu.name) then
      return player.phase == Player.Start or (player:getMark("@wd__bohu-turn") ~= 0 and string.find(player:getMark("@wd__bohu-turn"), "3") and
        player.phase == Player.Discard and player:isWounded())
    end
  end,
  on_cost = function(self, event, target, player)
    if player.phase == Player.Start then
      return player.room:askToSkillInvoke(player, { skill_name = wd__bohu.name })
    else
      local targets = player.room:askToChoosePlayers(player, {
        targets = table.map(table.filter(player.room:getOtherPlayers(player), function(p)
          return not p:isKongcheng()
        end), Util.IdMapper),
        min_num = 1,
        max_num = 2,
        prompt = "#wd__bohu-choose:::"..player:getLostHp(),
        skill_name = wd__bohu.name
      })
      if #targets > 0 then
        player.room:sortPlayersByAction(targets)
        event:setCostData(self, targets)
        return true
      end
    end
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    if player.phase == Player.Start then
      local choices = {"wd__bohu1", "wd__bohu2"}
      local n = 1
      if player:getMark("wd__bohu_updata") > 0 then
        n = 2
        table.insert(choices, "wd__bohu3")
      end
      for i = 1, n, 1 do
        local choice = room:askToChoice(player, {
          choices = choices,
          skill_name = wd__bohu.name,
          prompt = "#wd__bohu-choice"
        })
        if i == 1 then
          room:setPlayerMark(player, "@wd__bohu-turn", string.sub(choice, 9))
        else
          room:setPlayerMark(player, "@wd__bohu-turn", player:getMark("@wd__bohu-turn").."，"..string.sub(choice, 9))
        end
        table.removeOne(choices, choice)
        if choice == "wd__bohu1" then
          local choices2 = {}
          for j = 0, player.hp, 1 do
            table.insert(choices2, tostring(j))
          end
          if #choices2 > 0 then
            local choice2 = room:askToChoice(player, {
              choices = choices2,
              skill_name = wd__bohu.name,
              prompt = "#wd__bohu1-choice"
            })
            if choice2 ~= "0" then
              room:loseHp(player, tonumber(choice2), wd__bohu.name)
              if player.dead then break end
            end
          end
        end
      end
    else
      local numMap = {}
      for _, pid in ipairs(event:getCostData(self)) do
        local p = room:getPlayerById(pid)
        local n = math.min(#p.player_cards[Player.Hand], player:getLostHp())
        if n > 0 and not player.dead then
          local cards = room:askToCards(p, {
            min_num = n,
            max_num = n,
            pattern = ".",
            prompt = "#wd__bohu-give::"..player.id..":"..n,
            skill_name = wd__bohu.name
          })
          room:obtainCard(player, cards, false, fk.ReasonGive, pid, wd__bohu.name)
          numMap[pid] = #cards
        end
      end
      for _, pid in ipairs(event:getCostData(self)) do
        local p = room:getPlayerById(pid)
        local n = math.min(numMap[pid] or 0, #player:getCardIds("he"))
        if n > 0 and not p.dead then
          local cards = room:askToCards(player, {
            min_num = n,
            max_num = n,
            pattern = ".",
            prompt = "#wd__bohu-give::"..p.id..":"..n,
            skill_name = wd__bohu.name
          })
          room:obtainCard(p, cards, false, fk.ReasonGive, player.id, wd__bohu.name)
        end
      end
    end
  end,
})

wd__bohu:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player)
    if player:hasSkill(wd__bohu.name) and player:getMark("@wd__bohu-turn") ~= 0 and string.find(player:getMark("@wd__bohu-turn"), "2") then
      return data.card.trueName == "slash" and player:isWounded()
    end
  end,
  on_use = function(self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getLostHp() - 1
  end,
})

wd__bohu:addEffect('distance', {
  correct_func = function(self, from, to)
    if from:hasSkill(wd__bohu.name) and from:getMark("@wd__bohu-turn") ~= 0 and string.find(from:getMark("@wd__bohu-turn"), "1") then
      return -from:getLostHp()
    end
    return 0
  end,
})

return wd__bohu
