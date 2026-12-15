-- General: 魔貂蝉 (tj272__modiaochan) / Skill: 幻惑 (tj272__huanhuo)
-- adapted from ol/pkg/ol_mo/skills/huanhuo.lua (FreeKill community package, GPL-3.0)
local tj272__huanhuo = fk.CreateSkill {
  name = "tj272__huanhuo",
}

Fk:loadTranslationTable{
  ["tj272__huanhuo"] = "幻惑",
  [":tj272__huanhuo"] = "①每轮开始时，你选择两名其他角色，称为“幻惑”角色。②“幻惑”角色下回合出牌阶段若有可使用的手牌，则使用前两张牌时随机选中一张可使用的手牌。③“幻惑”角色下回合出牌阶段使用前两张牌时随机弃置一张牌。④“幻惑”角色在“幻惑②”效果期间不能使用发动时机为出牌阶段空闲时间点的技能。",

  ["@tj272__huanhuo"] = "幻惑",
  ["#tj272__huanhuo-choose"] = "幻惑：选择两名其他角色，其下回合出牌阶段使用的前两张牌随机选定，且各随机弃置一张牌",
  ["#tj272__huanhuo-use"] = "幻惑：你须使用此牌，否则结束出牌阶段",

}

tj272__huanhuo:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj272__huanhuo.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj272__huanhuo.name
    local room = player.room

    local others = room:getOtherPlayers(player, false)
    if #others == 0 then
      room:setPlayerMark(player, "tj272__huanhuo_tos", 0)
      return false
    end
    local n = math.min(2, #others)
    local tos = room:askToChoosePlayers(player, {
      min_num = n,
      max_num = n,
      targets = others,
      skill_name = skillName,
      prompt = "#tj272__huanhuo-choose",
      cancelable = false,
    })
    -- “幻惑”角色：本轮选出的两名角色（闭月用），换轮时重选
    room:setPlayerMark(player, "tj272__huanhuo_tos", table.map(tos, Util.IdMapper))
    for _, p in ipairs(tos) do
      room:setPlayerMark(p, "@tj272__huanhuo", 2)
    end
  end,
})

tj272__huanhuo:addEffect(fk.BeforePlayCard, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:isAlive() and
      player:getMark("@tj272__huanhuo") > 0 and
      table.find(player:getCardIds("h"), function(id) return #Fk:getCardById(id):getAvailableTargets(player) > 0 end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj272__huanhuo.name
    local room = player.room

    while player:getMark("@tj272__huanhuo") > 0 and not data.phase_end do
      local availableCards = table.filter(player:getCardIds("h"),
        function(id) return #Fk:getCardById(id):getAvailableTargets(player) > 0 end
      )

      if #availableCards == 0 then
        return false
      end

      local use = room:askToUseRealCard(
        player,
        {
          pattern = room:tableRandomPick(availableCards, 1),
          skill_name = skillName,
          prompt = "#tj272__huanhuo-use",
          extra_data = {
            bypass_times = false,
            extraUse = false,
          },
        }
      )

      if not use then
        data.phase_end = true
      end
    end
  end,
})

tj272__huanhuo:addEffect(fk.CardUsing, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj272__huanhuo") > 0 and player.phase == Player.Play
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj272__huanhuo.name
    local room = player.room

    room:removePlayerMark(player, "@tj272__huanhuo")
    local cards = table.filter(player:getCardIds("he"), function(id) return not player:prohibitDiscard(id) end)
    if #cards > 0 then
      room:throwCard(table.random(cards), skillName, player, player)
    end
  end,
})

tj272__huanhuo:addEffect(fk.EventPhaseEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player.phase == Player.Play and player:getMark("@tj272__huanhuo") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj272__huanhuo", 0)
  end,
})

-- 必须选两人：先选手牌多的敌人（打乱其出牌并随机弃牌），不够再补手牌最少的人
tj272__huanhuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local n = ai.data[4].num or 2
    local targets = table.simpleClone(ai:getEnabledTargets())
    table.sort(targets, function(a, b)
      local ea, eb = ai:isEnemy(a) and 1 or 0, ai:isEnemy(b) and 1 or 0
      if ea ~= eb then return ea > eb end
      if ea == 1 then return a:getHandcardNum() > b:getHandcardNum() end
      return a:getHandcardNum() < b:getHandcardNum()
    end)
    return table.slice(targets, 1, n + 1), 1
  end,
})

return tj272__huanhuo
