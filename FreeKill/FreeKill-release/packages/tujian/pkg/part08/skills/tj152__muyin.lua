-- General: 族吴班 (tj152__zuwuban)
-- Skill: 穆荫 (tj152__muyin)
-- adapted from ol/pkg/menfa/skills/muyin.lua

local muyin = fk.CreateSkill{
  name = "tj152__muyin",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["tj152__muyin"] = "穆荫",
  [":tj152__muyin"] = "宗族技，回合开始时，你可以令一名手牌上限不为全场最大的同族角色获得一个阴阳鱼，其回合结束时从牌堆中获得一张红桃基本牌。",

  ["#tj152__muyin-choose"] = "穆荫：你可以令一名同族角色获得一个“阴阳鱼”，其回合结束时获得一张<font color='red'>♥</font>基本牌",
  ["@@tj152__muyin"] = "穆荫",
}

local U = require "packages.utility.utility"

---@param player Player
---@return boolean
local function canChoose(player, p)
  return U.FamilyMember(player, p) and
    not table.every(Fk:currentRoom().alive_players, function (q)
      return p:getMaxCards() >= q:getMaxCards()
    end)
end

muyin:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(muyin.name) and
      table.find(player.room.alive_players, function(p)
        return canChoose(player, p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return canChoose(player, p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = muyin.name,
      prompt = "#tj152__muyin-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, "@tj02__yinyangfish", 1)
    room:handleAddLoseSkills(to, "tj02__yinyangfish&", nil, false, true)
    room:setPlayerMark(to, "@@tj152__muyin", 1)
  end,
})

-- the chosen role gains a heart basic card from the draw pile at the end of its (next) turn
muyin:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj152__muyin") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj152__muyin", 0)
    if player.dead then return end
    local cards = room:getCardsFromPileByRule(".|.|heart|.|.|basic")
    if #cards > 0 then
      room:obtainCard(player, cards, true, fk.ReasonJustMove, player, muyin.name)
    end
  end,
})

-- 只给友方（含自己），优先手牌最少的
muyin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return muyin
