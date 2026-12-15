-- General: 神姜维 (tj370__shenjiangwei) / Skill: 天涛 (tj370__tiantao)
-- adapted from mobile/pkg/mobile_shiji/skills/tiantao.lua (FreeKill community package, GPL-3.0)
local tj370__tiantao = fk.CreateSkill{
  name = "tj370__tiantao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj370__tiantao"] = "天涛",
  [":tj370__tiantao"] = "锁定技，结束阶段，你选择一个区域并弃置其中所有牌，然后依次弃置任意名其他角色相同区域的各一张牌。因此弃置区域内牌且未弃置【杀】的角色各失去1点体力。",

  ["#tj370__tiantao-choice"] = "天涛：选择1个区域，弃置其中的所有牌",
  ["#tj370__tiantao-choose"] = "天涛：选择任意名其他角色，弃置这些角色的%arg各1张牌",

}

tj370__tiantao:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj370__tiantao.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local skillName = tj370__tiantao.name
    local room = player.room
    local choice = room:askToChoice(
      player,
      {
        choices = { "$Hand", "$Equip", "$Judge" },
        skill_name = skillName,
        prompt = "#tj370__tiantao-choice",
      }
    )
    local areaMapper = {
      ["$Hand"] = "h",
      ["$Equip"] = "e",
      ["$Judge"] = "j",
    }
    local area = areaMapper[choice]
    local card
    local loseHp = { player }
    local cards = table.filter(player:getCardIds(area), function(id)
      card = Fk:getCardById(id)
      if not player:prohibitDiscard(card) then
        if #loseHp > 0 and card.trueName == "slash" then
          loseHp = {}
        end
        return true
      end
    end)
    if #cards > 0 then
      room:throwCard(cards, skillName, player, player)
      if player.dead then return end
    else
      loseHp = {}
    end

    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and #p:getCardIds(area) > 0
    end)
    if #targets > 0 then
      targets = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 998,
        targets = targets,
        skill_name = skillName,
        prompt = "#tj370__tiantao-choose:::" .. choice,
        cancelable = false,
      })
      --room:sortByAction(targets)
      for _, p in ipairs(targets) do
        if not (player.dead or p.dead or #p:getCardIds(area) == 0) then
          local id = room:askToChooseCard(player, {
            target = p,
            skill_name = skillName,
            flag = area,
          })
          if Fk:getCardById(id).trueName ~= "slash" then
            table.insert(loseHp, p)
          end
          room:throwCard(id, skillName, p, player)
        end
      end
    end

    for _, p in ipairs(loseHp) do
      if not p.dead then
        room:loseHp(p, 1, skillName, player)
      end
    end
  end,
})

-- AI (batch3, locked skill internal choices): pick the area with the best trade (engine default "$Hand" throws our
-- whole hand); then strip enemies (hand/equip) or friends (judge area).
local AREA = { ["$Hand"] = "h", ["$Equip"] = "e", ["$Judge"] = "j" }
tj370__tiantao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    local best, best_val = nil, -9999
    for _, c in ipairs(ai.data[1]) do
      local a = AREA[c]
      if a then
        local mine = player:getCardIds(a)
        local v = -40 * #mine
        if a ~= "j" and #mine > 0 and not table.find(mine, function(id) return Fk:getCardById(id).trueName == "slash" end) then
          v = v - 200
        end
        if a == "j" then v = v + 60 * #mine end
        for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
          if #p:getCardIds(a) > 0 then
            if a == "j" then v = v + (ai:isFriend(p) and 60 or -60)
            elseif ai:isEnemy(p) then v = v + 150 end
          end
        end
        if v > best_val then best, best_val = c, v end
      end
    end
    return { best or ai.data[1][1] }, 1
  end,
})
tj370__tiantao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local judge = (ai.data[2] or ""):find("$Judge", 1, true) ~= nil
    local res = table.filter(ai:getEnabledTargets(), function(p)
      if judge then return ai:isFriend(p) end
      return ai:isEnemy(p)
    end)
    if #res == 0 then
      res = table.filter(ai:getEnabledTargets(), function(p) return not ai:isFriend(p) end)
      if judge or #res == 0 then res = { ai:getEnabledTargets()[1] } end
    end
    return res, 1
  end,
})

return tj370__tiantao
