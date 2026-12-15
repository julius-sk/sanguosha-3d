
local lulian = fk.CreateSkill{
  name = "ofl_shi__lulian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__lulian"] = "戮连",
  [":ofl_shi__lulian"] = "锁定技，你使用手牌结算结束后，若有目标角色：体力值不大于你，所有目标角色横置其武将牌；"..
  "装备区牌数不大于你，你摸一张牌。乘势：你对一名角色造成1点火焰伤害。",

  ["#ofl_shi__lulian-choose"] = "戮连：对一名角色造成1点火焰伤害",

  ["$ofl_shi__lulian1"] = "本朝可无天子，可无我孙綝否？",
  ["$ofl_shi__lulian2"] = "朝事在君，生杀在我！",
  ["$ofl_shi__lulian3"] = "莫言泉下孤苦，自有汝族相陪！",
  ["$ofl_shi__lulian4"] = "我心性善，不忍见离，自许汝举族团圆！",
}

lulian:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lulian.name) and
      data:isUsingHandcard(player) and
      table.find(data.tos, function (p)
        return p.hp <= player.hp or #p:getCardIds("e") <= #player:getCardIds("e")
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local choices = {}
    for _, p in ipairs(data.tos) do
      if p.hp <= player.hp then
        table.insert(choices, "hp")
      end
      if #p:getCardIds("e") <= #player:getCardIds("e") then
        table.insert(choices, "e")
      end
    end

    if #choices > 0 then
      local audioIndex = #choices < 2 and { 1, 2 } or { 3, 4 }
      event:setCostData(self, { choices = choices, audio_index = table.random(audioIndex) })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = event:getCostData(self).choices

    if table.contains(choices, "hp") then
      for _, p in ipairs(room:getAlivePlayers()) do
        if table.contains(data.tos, p) and not p.chained then
          p:setChainState(true)
        end
      end
    end
    if player.dead then return end
    if table.contains(choices, "e") then
      player:drawCards(1, lulian.name)
    end
    if player:isAlive() and #choices > 1 then
      local to = room:askToChoosePlayers(player, {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = 1,
        prompt = "#ofl_shi__lulian-choose",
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
