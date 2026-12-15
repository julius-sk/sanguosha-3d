-- General: tj220__mouzhuran (谋朱然)  Skill: 镇御
-- adapted from ol/pkg/ol_exyj/skills/zhenshan.lua (cardless basic-card view-as with a cost paid in before_use)

local zhenyu = fk.CreateSkill {
  name = "tj220__zhenyu",
}

Fk:loadTranslationTable{
  ["tj220__zhenyu"] = "镇御",
  [":tj220__zhenyu"] = "当你需要使用基本牌时，你可以横置一名角色，然后视为使用之。若如此做，此技能失效直到本轮结束时或你从手牌中使用了以此法使用的基本牌。",

  ["#tj220__zhenyu"] = "镇御：你可以横置一名角色，视为使用一张基本牌",
  ["#tj220__zhenyu-choose"] = "镇御：请选择一名角色横置",
  ["@tj220__zhenyu-round"] = "镇御",
}

local function hasUnchained(player)
  return table.find(Fk:currentRoom().alive_players, function(p)
    return not p.chained
  end) ~= nil
end

zhenyu:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#tj220__zhenyu",
  card_filter = Util.FalseFunc,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  interaction_helper = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(zhenyu.name, all_names, {})
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, zhenyu.name)
  end,
  before_use = function(self, player, use)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p.chained
    end)
    if #targets == 0 then return "" end
    local to = room:askToChoosePlayers(player, {
      skill_name = zhenyu.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj220__zhenyu-choose",
      cancelable = false,
    })[1]
    to:setChainState(true)
    if player.dead then return "" end
    -- the skill is invalid until the end of the round, or until the same basic card is used from hand
    room:setPlayerMark(player, "tj220__zhenyu-round", use.card.trueName)
    room:setPlayerMark(player, "@tj220__zhenyu-round", use.card.trueName)
    room:invalidateSkill(player, zhenyu.name, "-round")
  end,
  enabled_at_play = function(self, player)
    return hasUnchained(player)
  end,
  enabled_at_response = function(self, player, response)
    return not response and hasUnchained(player)
  end,
})

zhenyu:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj220__zhenyu-round") ~= 0 and
      data.card.type == Card.TypeBasic and data.card.trueName == player:getMark("tj220__zhenyu-round") and
      not table.contains(data.card.skillNames, zhenyu.name) and data:isUsingHandcard(player)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj220__zhenyu-round", 0)
    room:setPlayerMark(player, "@tj220__zhenyu-round", 0)
    room:validateSkill(player, zhenyu.name, "-round")
  end,
})

-- 出牌阶段只在需要时用：受伤且体力 <= 2 视为【桃】；手里没有【杀】、体力 >= 3 时视为【杀】打敌人。
-- 响应（闪/桃/酒）交给引擎默认方案。
zhenyu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    if player:isWounded() and player.hp <= 2 then
      local peach = Fk:cloneCard("peach", nil, nil, self.skill_name)
      if player:canUse(peach) and player:canUseTo(peach, player) then return { {}, {}, "peach" }, 300 end
    end
    if player.hp >= 3 and not table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end) then
      local slash = Fk:cloneCard("slash", nil, nil, self.skill_name)
      if player:canUse(slash) then
        local best, best_val = nil, 0
        for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
          if ai:isEnemy(p) and player:canUseTo(slash, p) then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = { p }, card = slash }
            end)
            if v > best_val then best, best_val = { {}, { p }, "slash" }, v end
          end
        end
        return best, best_val
      end
    end
    return nil
  end,
})
-- 横置：优先没横置的敌人（截路能再拆它的牌），否则自己
zhenyu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and not p:isNude() then return { p }, 1 end
    end
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return { table.contains(targets, ai.player) and ai.player or targets[1] }, 1
  end,
})

return zhenyu
