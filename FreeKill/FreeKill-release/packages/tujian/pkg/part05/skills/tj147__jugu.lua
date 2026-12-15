-- 谋糜竺 (tj147__moumizhu) / 巨贾 (tj147__jugu)
-- adapted from ol/pkg/xinghe/skills/jugu.lua (FreeKill community package, GPL-3.0)

local tj147__jugu = fk.CreateSkill{
  name = "tj147__jugu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj147__jugu"] = "巨贾",
  ["#tj147__jugu-choice"] = "巨贾：选择要视为使用的牌",
  ["#tj147__jugu-choose"] = "巨贾：选择至多%arg名角色，视为对这些角色使用【%arg2】",
  [":tj147__jugu"] = "锁定技，你的手牌上限+X；游戏开始时，你摸X张牌。你的回合开始时，你选择至多X名角色，视为对这些角色使用了一张【五谷丰登】或【逐鹿天下】。（X为你的体力上限）",

}

tj147__jugu:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj147__jugu.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:drawCards(player, player.maxHp, tj147__jugu.name)
  end,
})
-- turn start: choose up to X characters, virtually use amazing_grace or certamen on them
tj147__jugu:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj147__jugu.name) and player.maxHp > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = table.filter({ "amazing_grace", "certamen" }, function(name)
      return Fk.all_card_types[name] ~= nil and
        not player:prohibitUse(Fk:cloneCard(name, Card.NoSuit, 0, tj147__jugu.name))
    end)
    if #names == 0 then return end
    local choice = room:askToChoice(player, {
      choices = names,
      skill_name = tj147__jugu.name,
      prompt = "#tj147__jugu-choice",
    })
    local card = Fk:cloneCard(choice, Card.NoSuit, 0, tj147__jugu.name)
    local targets = table.filter(room.alive_players, function(p)
      return not player:isProhibited(p, card)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = player.maxHp,
      prompt = "#tj147__jugu-choose:::" .. player.maxHp .. ":" .. choice,
      skill_name = tj147__jugu.name,
      cancelable = false,
    })
    if #tos == 0 then return end
    room:sortByAction(tos)
    room:useVirtualCard(choice, nil, player, tos, tj147__jugu.name, true)
  end,
})

tj147__jugu:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(tj147__jugu.name) then
      return player.maxHp
    end
  end,
})

-- AI：自己装备少（≤1 件）时选【逐鹿天下】拿装备，否则【五谷丰登】；目标只选自己和队友（自己在前）。
tj147__jugu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "certamen") and #ai.player:getCardIds("e") <= 1 then
      return { "certamen" }, 1
    end
    if table.contains(choices, "amazing_grace") then return { "amazing_grace" }, 1 end
    return { choices[1] }, 1
  end,
})
tj147__jugu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local max = ai.data[4].num or 1
    local ret = {}
    local targets = ai:getEnabledTargets()
    if table.contains(targets, ai.player) then table.insert(ret, ai.player) end
    for _, p in ipairs(targets) do
      if #ret >= max then break end
      if p ~= ai.player and ai:isFriend(p) then table.insert(ret, p) end
    end
    if #ret == 0 then ret = { targets[1] } end
    return ret, 1
  end,
})

return tj147__jugu
