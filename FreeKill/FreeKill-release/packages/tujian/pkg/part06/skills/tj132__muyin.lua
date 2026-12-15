-- General: tj132__zuwuyi (族吴懿)  Skill: tj132__muyin (穆荫)
-- adapted from ol/menfa/skills/muyin.lua
local U = require "packages.utility.utility"

local muyin = fk.CreateSkill{
  name = "tj132__muyin",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["tj132__muyin"] = "穆荫",
  [":tj132__muyin"] = "宗族技，回合开始时，你可以令一名手牌上限不为全场最大的同族角色获得一个阴阳鱼，其回合结束时从牌堆中获得一张红桃基本牌。",

  ["#tj132__muyin-choose"] = "穆荫：你可以令一名同族角色获得一个“阴阳鱼”，其回合结束时获得一张红桃基本牌",
  ["@@tj132__muyin"] = "穆荫",
}

-- this general belongs to the Chenliu Wu family (陈留吴氏)
U.addFamilyMember("zuwuyi", "chenliu_wu")

local function getTargets(player)
  local room = player.room
  return table.filter(room.alive_players, function(p)
    return U.FamilyMember(player, p) and
      not table.every(room.alive_players, function(q)
        return p:getMaxCards() >= q:getMaxCards()
      end)
  end)
end

muyin:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(muyin.name) and #getTargets(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = getTargets(player),
      skill_name = muyin.name,
      prompt = "#tj132__muyin-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, "@tj02__yinyangfish", 1)
    if not to:hasSkill("tj02__yinyangfish&", true) then
      room:handleAddLoseSkills(to, "tj02__yinyangfish&", nil, false, true)
    end
    room:setPlayerMark(to, "@@tj132__muyin", 1)
  end,
})

muyin:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj132__muyin") > 0 and not player.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj132__muyin", 0)
    local ids = room:getCardsFromPileByRule(".|.|heart|.|.|basic", 1, "drawPile")
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, muyin.name)
    end
  end,
})

-- 只给友方（含自己）阴阳鱼，优先手牌少的
muyin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local friends = table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if #friends == 0 then return {}, 0 end
    table.sort(friends, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    return { friends[1] }, 1
  end,
})

return muyin
