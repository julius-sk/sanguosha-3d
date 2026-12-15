-- General: 谋鲁肃 (tj205__moulusu) / Skill: 盟谋 (tj205__mengmou)
-- adapted from tenyear/pkg/tenyear_mou/skills/mengmou.lua (FreeKill community package, GPL-3.0)
local tj205__mengmou = fk.CreateSkill {
  name = "tj205__mengmou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj205__mengmou"] = "盟谋",
  [":tj205__mengmou"] = "转换技，游戏开始时可自选阴阳状态。当你获得其他角色的手牌，或其他角色获得你的牌后，你可令该角色：①阳：使用至多X张【杀】，每造成1点伤害你与其回复1点体力；②阴：打出X张【杀】，每少打出一张失去1点体力（每回合各限一次，X为你的体力上限）。",
  ["#tymou_switch-choice"] = "%arg：选择阴阳状态",
  ["tymou_switch"] = "%arg（%arg2）",

  ["#tj205__mengmou-yang-invoke"] = "盟谋：令 %dest 使用%arg张【杀】，造成伤害后你与其回复体力",
  ["#tj205__mengmou-yin-invoke"] = "盟谋：令 %dest 打出%arg张【杀】，每少打出一张其失去1点体力",
  ["#tj205__mengmou-yang-choose"] = "盟谋：令一名角色使用%arg张【杀】，造成伤害后你与其回复体力",
  ["#tj205__mengmou-yin-choose"] = "盟谋：令一名角色打出%arg张【杀】，每少打出一张其失去1点体力",
  ["#tj205__mengmou-slash"] = "盟谋：你可以连续使用【杀】，造成伤害后双方回复体力（第%arg张，共%arg2张）",
  ["#tj205__mengmou-ask"] = "盟谋：你需连续打出【杀】，每少打出一张你失去1点体力（第%arg张，共%arg2张）",

}

local U = require "packages.utility.utility"

tj205__mengmou:addEffect(fk.AfterCardsMove, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj205__mengmou.name) and
      player:getMark("tj205__mengmou_"..player:getSwitchSkillState(tj205__mengmou.name, false, true).."-turn") == 0 then
      local targets = {}
      for _, move in ipairs(data) do
        if move.toArea == Card.PlayerHand or move.toArea == Card.PlayerEquip then
          if move.from == player and move.to and move.to ~= player and not table.contains(targets, move.to) then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                table.insert(targets, move.to)
                break
              end
            end
          elseif move.to == player and move.from and move.from ~= player and not table.contains(targets, move.from) then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand then
                table.insert(targets, move.from)
                break
              end
            end
          end
        end
      end
      targets = table.filter(targets, function (p)
        return not p.dead
      end)
      if #targets > 0 then
        event:setCostData(self, {extra_data = targets})
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.simpleClone(event:getCostData(self).extra_data)
    local prompt = "#tj205__mengmou-"..player:getSwitchSkillState(tj205__mengmou.name, false, true)
    if #targets == 1 then
      if room:askToSkillInvoke(player, {
        skill_name = tj205__mengmou.name,
        prompt = prompt.."-invoke::"..targets[1].id..":"..player.maxHp
      }) then
        event:setCostData(self, {tos = targets})
        return true
      end
    else
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = tj205__mengmou.name,
        prompt = prompt.."-choose::"..targets[1].id..":"..player.maxHp,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    U.SetSwitchSkillState(player, tj205__mengmou.name, player:getSwitchSkillState(tj205__mengmou.name, false))
    room:setPlayerMark(player, "tj205__mengmou_"..player:getSwitchSkillState(tj205__mengmou.name, true, true).."-turn", 1)
    local to = event:getCostData(self).tos[1]
    local n = player.maxHp
    if player:getSwitchSkillState(tj205__mengmou.name, true) == fk.SwitchYang then
      local count = 0
      for i = 1, n, 1 do
        if to.dead then return end
        local use = room:askToUseCard(to, {
          skill_name = tj205__mengmou.name,
          pattern = "slash",
          prompt = "#tj205__mengmou-slash:::"..i..":"..n,
          extra_data = {
            bypass_times = true,
            extraUse = true,
          },
          cancelable = true,
        })
        if use then
          room:useCard(use)
          if use.damageDealt then
            for _, p in ipairs(room.players) do
              if use.damageDealt[p] then
                count = count + use.damageDealt[p]
              end
            end
          end
        else
          break
        end
      end
      if count > 0 then
        if not player.dead then
          room:recover{
            who = player,
            num = count,
            recoverBy = player,
            skillName = tj205__mengmou.name,
          }
        end
        if not to.dead then
          room:recover{
            who = to,
            num = count,
            recoverBy = player,
            skillName = tj205__mengmou.name,
          }
        end
      end
    else
      local count = 0
      for i = 1, n, 1 do
        if to.dead then return end
        local respond = room:askToResponse(to, {
          skill_name = tj205__mengmou.name,
          pattern = "slash",
          prompt = "#tj205__mengmou-ask:::"..i..":"..n,
          cancelable = true,
        })
        if respond then
          count = i
          room:responseCard(respond)
        end
        if not (respond and not respond.nullified) then
          break
        end
      end
      if not to.dead and n > count then
        room:loseHp(to, n - count, tj205__mengmou.name)
      end
    end
  end,
})

tj205__mengmou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj205__mengmou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::tj205__mengmou:yang", "tymou_switch:::tj205__mengmou:yin" },
      skill_name = tj205__mengmou.name,
      prompt = "#tymou_switch-choice:::tj205__mengmou",
    })
    choice = choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin
    U.SetSwitchSkillState(player, tj205__mengmou.name, choice)
  end,
})

-- AI (batch3): 阳 (use 杀, both recover) only for friends, 阴 (play 杀 or lose hp) only for enemies; start in 阴.
local function mengmouGood(ai, p)
  local yang = ai.player:getSwitchSkillState("tj205__mengmou") == fk.SwitchYang
  if yang then return ai:isFriend(p) end
  return ai:isEnemy(p)
end
tj205__mengmou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    return to ~= nil and mengmouGood(ai, to)
  end,
})
tj205__mengmou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if mengmouGood(ai, p) then return { p }, 1 end
    end
    return {}, 0
  end,
})
tj205__mengmou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:endsWith("yin") then return { c }, 1 end
    end
    return { ai.data[1][1] }, 0
  end,
})

return tj205__mengmou
