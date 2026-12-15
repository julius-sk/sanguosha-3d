-- General: 族荀采 (tj342__zuxuncai) / Skill: 蹈节 (tj342__daojie)
-- adapted from ol/pkg/menfa/skills/daojie.lua (FreeKill community packages, GPL-3.0)
-- 同族判定用 utility 的 FamilyMember（族荀采与图鉴的荀氏武将在 ../generals.lua 里登记进“颍川荀”）。
-- “非伤害类锦囊牌”按官方理解为非伤害类普通锦囊牌；此牌已不在处理区时只执行失去体力 / 技能，不给牌。
local daojie = fk.CreateSkill{
  name = "tj342__daojie",
  tags = { Skill.Family, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj342__daojie"] = "蹈节",
  [":tj342__daojie"] = "宗族技，锁定技，每回合你使用的首张非伤害类锦囊牌结算结束后，你失去1点体力或一个锁定技，令一名同族角色获得此牌。",

  ["#tj342__daojie-choice"] = "蹈节：失去1点体力，或失去一个锁定技",
  ["#tj342__daojie-choose"] = "蹈节：令一名同族角色获得此%arg",
}

local U = require "packages.utility.utility"

daojie:addEffect(fk.CardUseFinished, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(daojie.name) then return false end
    if not data.card:isCommonTrick() or data.card.is_damage_card then return false end
    local room = player.room
    local use_event = room.logic:getCurrentEvent()
    local first
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
      local u = e.data
      if u.from == player and u.card:isCommonTrick() and not u.card.is_damage_card then
        first = e.id
        return true
      end
      return false
    end, Player.HistoryTurn)
    return first == use_event.id
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = table.filter(player:getSkillNameList(), function(s)
      return Fk.skills[s] and Fk.skills[s]:hasTag(Skill.Compulsory, false)
    end)
    table.insert(skills, "loseHp")
    local choice = room:askToChoice(player, {
      choices = skills,
      skill_name = daojie.name,
      prompt = "#tj342__daojie-choice",
      detailed = true,
    })
    if choice == "loseHp" then
      room:loseHp(player, 1, daojie.name)
    else
      room:handleAddLoseSkills(player, "-" .. choice)
    end
    local ids = Card:getIdList(data.card)
    if player.dead or #ids == 0 or not table.every(ids, function(id)
      return room:getCardArea(id) == Card.Processing
    end) then return end
    local targets = table.filter(room.alive_players, function(p)
      return U.FamilyMember(player, p)
    end)
    if #targets == 0 then return end
    local to = targets[1]
    if #targets > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1, max_num = 1, targets = targets,
        skill_name = daojie.name, prompt = "#tj342__daojie-choose:::" .. data.card:toLogString(), cancelable = false,
      })[1] or targets[1]
    end
    room:obtainCard(to, data.card, true, fk.ReasonPrey, player, daojie.name)
  end,
})

-- AI（锁定技内部选择）：体力 ≥3 失去体力，否则失去蹈节本身（默认会选第一项，常常是点盏）；牌给自己
daojie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if ai.player.hp >= 3 or not table.contains(choices, daojie.name) then
      if table.contains(choices, "loseHp") then return { "loseHp" }, 1 end
    end
    if table.contains(choices, daojie.name) then return { daojie.name }, 1 end
    return { choices[#choices] }, 0
  end,
})
daojie:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:getEnabledTargets()
    if table.contains(tos, ai.player) then return { ai.player }, 1 end
    local f = table.find(tos, function(p) return ai:isFriend(p) end)
    return { f or tos[1] }, 1
  end,
})

return daojie
