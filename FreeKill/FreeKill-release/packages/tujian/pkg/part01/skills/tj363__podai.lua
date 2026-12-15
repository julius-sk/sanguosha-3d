-- General: tj363__huangfusong (皇甫嵩)  Skill: tj363__podai (破怠)
-- adapted from offline_new/pkg/piracy_e/skills/podai.lua (GPL-3.0)
local podai = fk.CreateSkill {
  name = "tj363__podai",
}

Fk:loadTranslationTable{
  ["tj363__podai"] = "破怠",
  [":tj363__podai"] = "每轮各限一次，一名角色的回合开始或结束时，你可以选择一项：①令其失去其描述中含有基本牌名或数字的一个技能直到你的出牌阶段结束；②令其摸3张牌，然后对其造成1点火焰伤害。③与其重复拼点直到无法拼点或拼点牌的点数同时出现奇数点数和偶数点数，每次拼点后，赢的角色视为对没赢的角色使用一张雷【杀】。",

  ["#tj363__podai-invoke"] = "破怠：是否对 %dest 执行一项？",
  ["tj363__podai1"] = "令其一个描述中含有基本牌名或数字的技能失效，直到你的出牌阶段结束",
  ["tj363__podai2"] = "令其摸三张牌，对其造成1点火焰伤害",
  ["tj363__podai3"] = "与其重复拼点，赢的角色视为对没赢的角色使用雷【杀】",
  ["#tj363__podai-skill"] = "破怠：令 %dest 的一个技能失效！",
  ["#tj363__podai"] = "%from 令 %to 的技能“%arg”失效！",
}

local digits = {
  "0", "1", "2", "3", "4", "5", "6", "7", "8", "9",
  "零", "一", "二", "三", "四", "五", "六", "七", "八", "九",
  "两", "十", "百", "千", "万"
}

-- skills of `target` whose description contains a basic card name or a number
local function getSkills(target)
  local skills = {}
  local basics = {}
  for _, card in pairs(Fk.all_card_types) do
    if card.type == Card.TypeBasic then
      table.insertIfNeed(basics, "【"..Fk:translate(card.trueName, "zh_CN").."】")
    end
  end
  for _, s in ipairs(target:getSkillNameList()) do
    if target:hasSkill(s) then
      local desc = Fk:translate(":"..s, "zh_CN")
      if table.find(basics, function(str) return string.find(desc, str, 1, true) ~= nil end) or
        table.find(digits, function(str) return string.find(desc, str, 1, true) ~= nil end) then
        table.insertIfNeed(skills, s)
      end
    end
  end
  return skills
end

local function getChoices(player, target)
  local choices = {}
  if player:getMark("tj363__podai1-round") == 0 and #getSkills(target) > 0 then
    table.insert(choices, "tj363__podai1")
  end
  if player:getMark("tj363__podai2-round") == 0 then
    table.insert(choices, "tj363__podai2")
  end
  if player:getMark("tj363__podai3-round") == 0 and target ~= player and player:canPindian(target) then
    table.insert(choices, "tj363__podai3")
  end
  return choices
end

local spec = {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(podai.name) and not target.dead and #getChoices(player, target) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local choices = getChoices(player, target)
    table.insert(choices, "Cancel")
    local choice = player.room:askToChoice(player, {
      choices = choices,
      skill_name = podai.name,
      prompt = "#tj363__podai-invoke::"..target.id,
      all_choices = {"tj363__podai1", "tj363__podai2", "tj363__podai3", "Cancel"},
    })
    if choice and choice ~= "" and choice ~= "Cancel" then
      event:setCostData(self, {tos = {target}, choice = choice})
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(player, choice.."-round", 1)
    if choice == "tj363__podai1" then
      local skills = getSkills(target)
      if #skills == 0 then return end
      local skill = room:askToChoice(player, {
        choices = skills,
        skill_name = podai.name,
        prompt = "#tj363__podai-skill::"..target.id,
        detailed = true,
      })
      if skill == nil or not table.contains(skills, skill) then
        skill = table.random(skills)
      end
      room:sendLog{
        type = "#tj363__podai",
        from = player.id,
        to = { target.id },
        arg = skill,
        toast = true,
      }
      -- the skill is switched off (not removed) so that it comes back intact afterwards
      room:invalidateSkill(target, skill, nil, podai.name)
      room:addTableMark(player, "tj363__podai_record", {target.id, skill})
    elseif choice == "tj363__podai2" then
      target:drawCards(3, podai.name)
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = podai.name,
        }
      end
    else
      -- safety cap; the loop normally ends by parity or by running out of hand cards
      for _ = 1, 30 do
        if player.dead or target.dead or not player:canPindian(target) then break end
        local pindian = player:pindian({target}, podai.name)
        local result = pindian.results[target]
        if result == nil or pindian.fromCard == nil or result.toCard == nil then break end
        local winner = result.winner
        if winner and not winner.dead then
          local loser = (winner == player) and target or player
          local slash = Fk:cloneCard("thunder__slash")
          slash.skillName = podai.name
          if not loser.dead and not winner:prohibitUse(slash) and not winner:isProhibited(loser, slash) then
            room:useVirtualCard("thunder__slash", nil, winner, loser, podai.name, true)
          end
        end
        if pindian.fromCard.number % 2 ~= result.toCard.number % 2 then break end
      end
    end
  end,
}

podai:addEffect(fk.TurnStart, spec)
podai:addEffect(fk.TurnEnd, spec)

local function restore(room, player)
  for _, dat in ipairs(player:getTableMark("tj363__podai_record")) do
    local p = room:getPlayerById(dat[1])
    if p then
      room:validateSkill(p, dat[2], nil, podai.name)
    end
  end
  room:setPlayerMark(player, "tj363__podai_record", 0)
end

-- the switched-off skills come back at the end of your play phase
podai:addEffect(fk.EventPhaseEnd, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and #player:getTableMark("tj363__podai_record") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    restore(player.room, player)
  end,
})

podai:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for i = 1, 3 do
    room:setPlayerMark(player, "tj363__podai"..i.."-round", 0)
  end
  restore(room, player)
end)

-- AI：对敌人优先令其技能失效；敌人体力 ≤1 时令其摸三张再受火伤；手里有 J 以上的大牌且手牌 ≥3 时与敌人拼点。
-- 对自己：“势策”在阳状态时选“摸三张+火焰伤害”（火伤会被势策防止并转为【火攻】），否则体力 ≥3 才选。不对队友用。
-- 选失效技能时按默认（第一个）。
podai:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local prompt = ai.data[6] or ""
    if not prompt:startsWith("#tj363__podai-invoke") then return { choices[1] }, 0 end
    local to = ai.room:getPlayerById(tonumber(prompt:split("::")[2]))
    if not to then return { "Cancel" }, 0 end
    if to == player then
      if table.contains(choices, "tj363__podai2") and
        (player:getSwitchSkillState("tj363__shice", false) == fk.SwitchYang or player.hp >= 3) then
        return { "tj363__podai2" }, 1
      end
    elseif ai:isEnemy(to) then
      if table.contains(choices, "tj363__podai1") then return { "tj363__podai1" }, 1 end
      if table.contains(choices, "tj363__podai2") and to.hp <= 1 then return { "tj363__podai2" }, 1 end
      if table.contains(choices, "tj363__podai3") and player:getHandcardNum() >= 3 and
        table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).number >= 11 end) then
        return { "tj363__podai3" }, 1
      end
    end
    return { "Cancel" }, 0
  end,
})

return podai
