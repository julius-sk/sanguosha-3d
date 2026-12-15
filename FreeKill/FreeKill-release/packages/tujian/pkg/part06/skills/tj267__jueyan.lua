-- General: tj267__zhanghuai (张怀)  Skill: tj267__jueyan (诀言)
-- adapted from tenyear/tenyear_huicui/skills/jueyanz.lua
local jueyanz = fk.CreateSkill{
  name = "tj267__jueyan",
  dynamic_desc = function (self, player)
    return "tj267__jueyan_inner:"
      ..(1 + player:getMark("tj267__jueyan_draw"))
      ..":"..(1 + player:getMark("tj267__jueyan_prey"))
      ..":"..(1 + player:getMark("tj267__jueyan_pindian"))
  end
}

Fk:loadTranslationTable{
  ["tj267__jueyan"] = "诀言",
  [":tj267__jueyan"] = "每回合每种类型的牌限一次，当你使用手牌指定唯一目标结算后，可以选择一项：1.摸一张牌；2.随机获得弃牌堆的一张牌；3.与一名角色拼点，赢的角色对没赢的角色造成1点伤害。然后，此次被选择的选项数值改为1，未选择的选项数值+1（至多为3）。",

  [":tj267__jueyan_inner"] = "当你使用仅指定唯一目标的手牌结算结束后（每回合每种类别限一次），你可以选择一项：<br>"..
  "1.摸{1}张牌；<br>2.随机获得弃牌堆{2}张牌；<br>3.与一名角色拼点，赢的角色对没赢的角色造成{3}点伤害。<br>"..
  "然后，此次选择的选项的数值改为1，其他选项的数值+1（至多为3）。",

  ["tj267__jueyan_draw"] = "摸%arg张牌",
  ["tj267__jueyan_prey"] = "随机获得弃牌堆%arg张牌",
  ["tj267__jueyan_pindian"] = "与一名角色拼点，赢者对没赢者造成%arg点伤害",
  ["#tj267__jueyan-choose"] = "诀言：与一名角色拼点，赢的角色对没赢的角色造成%arg点伤害",

}

jueyanz:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(jueyanz.name) and
      data:isUsingHandcard(player) and #data.tos > 0 and data:isOnlyTarget(data.tos[1]) and
      not table.contains(player:getTableMark("tj267__jueyan-turn"), data.card.type)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local all_choices = {
      "tj267__jueyan_draw:::"..(1 + player:getMark("tj267__jueyan_draw")),
      "tj267__jueyan_prey:::"..(1 + player:getMark("tj267__jueyan_prey")),
      "tj267__jueyan_pindian:::"..(1 + player:getMark("tj267__jueyan_pindian")),
      "Cancel",
    }
    local choices = table.simpleClone(all_choices)
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canPindian(p)
    end)
    if #targets == 0 then
      table.remove(choices, 3)
    end
    if #room.discard_pile == 0 then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = jueyanz.name,
      all_choices = all_choices,
    })
    if choice ~= "Cancel" then
      if choice:startsWith("tj267__jueyan_pindian") then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = jueyanz.name,
          prompt = "#tj267__jueyan-choose:::"..(1 + player:getMark("tj267__jueyan_pindian")),
          cancelable = true,
        })
        if #to > 0 then
          event:setCostData(self, {tos = to, choice = string.split(choice, ":")[1]})
          return true
        end
      else
        event:setCostData(self, {choice = string.split(choice, ":")[1]})
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:addTableMark(player, "tj267__jueyan-turn", data.card.type)
    local choice = event:getCostData(self).choice
    if choice == "tj267__jueyan_draw" then
      player:drawCards(1 + player:getMark("tj267__jueyan_draw"), jueyanz.name)
    elseif choice == "tj267__jueyan_prey" then
      local cards = room:tableRandomPick(room.discard_pile, 1 + player:getMark("tj267__jueyan_prey"))
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, jueyanz.name, nil, true, player)
    elseif choice == "tj267__jueyan_pindian" then
      local to = event:getCostData(self).tos[1]
      local pindian = player:pindian({to}, jueyanz.name)
      local winner = pindian.results[to].winner
      if winner then
        if winner == to then
          to = player
        end
        if not to.dead then
          room:damage{
            from = winner,
            to = to,
            damage = 1 + player:getMark("tj267__jueyan_pindian"),
            skillName = jueyanz.name,
          }
        end
      end
    end
    if not player.dead and player:hasSkill(jueyanz.name, true) then
      for _, c in ipairs({"tj267__jueyan_draw", "tj267__jueyan_prey", "tj267__jueyan_pindian"}) do
        if c == choice then
          room:setPlayerMark(player, c, 0)
        elseif player:getMark(c) < 2 then
          room:addPlayerMark(player, c, 1)
        end
      end
    end
  end,
})

jueyanz:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, name in ipairs({"tj267__jueyan_draw", "tj267__jueyan_prey", "tj267__jueyan_pindian", "tj267__jueyan-turn"}) do
    room:setPlayerMark(player, name, 0)
  end
end)

-- 手里有大点数牌且有可拼点的敌人时拼点，否则在摸牌/拿弃牌堆里选数值大的（同数值摸牌）；从不取消
local function jueyanPindianTargets(ai)
  return table.filter(ai.room:getOtherPlayers(ai.player, false), function(p)
    return ai:isEnemy(p) and ai.player:canPindian(p)
  end)
end
jueyanz:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local max_num = 0
    for _, id in ipairs(ai.player:getCardIds("h")) do
      max_num = math.max(max_num, Fk:getCardById(id).number)
    end
    local best, best_v = nil, -1
    for _, c in ipairs(ai.data[1]) do
      local n = tonumber(c:match(":(%d+)$") or "")
      if not n then -- "Cancel"
      elseif c:startsWith("tj267__jueyan_pindian") then
        if #jueyanPindianTargets(ai) > 0 and (max_num >= 12 or (max_num >= 10 and n >= 2)) then
          return { c }, 2 * n
        end
      elseif n > best_v or (n == best_v and c:startsWith("tj267__jueyan_draw")) then
        best, best_v = c, n
      end
    end
    return { best or ai.data[1][1] }, best_v
  end,
})
jueyanz:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local enemies = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #enemies == 0 then return {}, 0 end
    table.sort(enemies, function(a, b)
      if a:getHandcardNum() ~= b:getHandcardNum() then return a:getHandcardNum() < b:getHandcardNum() end
      return a.hp < b.hp
    end)
    return { enemies[1] }, 1
  end,
})

return jueyanz
