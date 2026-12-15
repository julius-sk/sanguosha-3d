
local lulian = fk.CreateSkill{
  name = "os__lulian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["os__lulian"] = "戮连",
  [":os__lulian"] = "锁定技，当你使用手牌结算结束后，若你没有此类别的手牌，且有目标角色：体力值小于等于你，此牌的所有目标横置；"..
  "装备区牌数小于等于你，你摸一张牌。乘势：你对一名角色造成1点火焰伤害。",

  ["#os__lulian-choose"] = "戮连：选择一名角色，对其造成1点火焰伤害",

  ["$os__lulian1"] = "尔首长寄颈上，今日吾来自取！",
  ["$os__lulian2"] = "今夷此贼三族，且看谁敢反我！",
  ["$os__lulian3"] = "天子已为我掌中玩物，这朝政自是由我来决！",
  ["$os__lulian4"] = "此书何人所为？可知诬告之罪！",
}

lulian:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(lulian.name) and
      data:isUsingHandcard(player) and
      not table.find(player:getCardIds("h"), function (id)
        return Fk:getCardById(id).type == data.card.type
      end) and
      table.find(data.tos, function (p)
        return p.hp <= player.hp or #p:getCardIds("e") <= #player:getCardIds("e")
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local activedBranches = {}
    for _, p in ipairs(data.tos) do
      if p.hp <= player.hp then
        table.insert(activedBranches, "branch_one")
      end
      if #p:getCardIds("e") <= #player:getCardIds("e") then
        table.insert(activedBranches, "branch_two")
      end
    end

    if #activedBranches > 0 then
      local audioIndex = #activedBranches < 2 and { 1, 2 } or { 3, 4 }
      event:setCostData(self, { activedBranches = activedBranches, audio_index = table.random(audioIndex) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local activedBranches = event:getCostData(self).activedBranches

    if table.contains(activedBranches, "branch_one") then
      for _, p in ipairs(room:getAlivePlayers()) do
        if table.contains(data.tos, p) and not p.chained then
          p:setChainState(true)
        end
      end
    end

    if not player:isAlive() then
      return false
    end

    if table.contains(activedBranches, "branch_two") then
      player:drawCards(1, lulian.name)
    end

    if player:isAlive() and #activedBranches > 1 then
      local to = room:askToChoosePlayers(player, {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = 1,
        prompt = "#os__lulian-choose",
        skill_name = lulian.name,
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = lulian.name,
      }
    end
  end,
})

return lulian
