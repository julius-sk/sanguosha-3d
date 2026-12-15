-- General: 谋张任 (tj294__mouzhangren) / Skill: 震弓 (tj294__zhengong)
-- adapted from tenyear/pkg/tenyear_mou/skills/zhengong.lua (FreeKill community package, GPL-3.0)
local tj294__zhengong = fk.CreateSkill {
  name = "tj294__zhengong",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj294__zhengong"] = "震弓",
  [":tj294__zhengong"] = "限定技，出牌阶段，你可以弃置任意张同名牌，然后对任意名其他角色造成共计与弃牌数等量的伤害，因此伤害的角色本回合非锁定技失效。",

  ["#tj294__zhengong-active"] = "震弓：弃置任意张同名牌，然后对任意名其他角色造成共计等量的伤害",
  ["#tj294__zhengong-target"] = "震弓：选择任意名其他角色，对这些角色分配%arg点伤害",
  ["#tj294__zhengong-number"] = "震弓：选择分配给%dest的伤害点数（至多为%arg）",
  ["@@tj294__zhengong-turn"] = "震弓",

}

tj294__zhengong:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj294__zhengong-active",
  min_card_num = 1,
  target_num = 0,
  card_filter = function(self, player, to_select, selected)
    if player:prohibitDiscard(to_select) then return false end
    if #selected == 0 then
      return true
    else
      return Fk:getCardById(to_select).trueName == Fk:getCardById(selected[1]).trueName
    end
  end,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local skillName = tj294__zhengong.name
    room:throwCard(effect.cards, skillName, player, player)
    if player.dead then return end
    local tos = room:getOtherPlayers(player, false)
    if #tos == 0 then return end
    local x = #effect.cards
    tos = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = x,
      prompt = "#tj294__zhengong-target:::" .. x,
      skill_name = skillName,
      cancelable = false
    })
    room:sortByAction(tos)
    local list = {}
    -- fix 2026-12-14：伤害“共计”等于弃牌数——每名后面的目标至少留 1 点，最后一名拿走剩余
    for i, p in ipairs(tos) do
      local rest = #tos - i
      local y = x - rest
      if rest > 0 and y > 1 then
        y = room:askToNumber(player, {
          min = 1,
          max = x - rest,
          skill_name = skillName,
          cancelable = false,
          prompt = "#tj294__zhengong-number::"..p.id..":"..(x - rest)
        })
      end
      x = x - y
      table.insert(list, y)
    end
    for i = 1, #list, 1 do
      local to = tos[i]
      if not to.dead then
        room:damage{
          from = player,
          to = to,
          damage = list[i],
          skillName = skillName,
        }
      end
    end
  end
}, { check_skill_limit = true })

--免伤技能之后，伤势之前，机制不明
tj294__zhengong:addEffect(fk.HpChanged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.damageEvent and data.damageEvent.skillName == tj294__zhengong.name
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@@tj294__zhengong-turn", 1)
    room:addPlayerMark(player, MarkEnum.UncompulsoryInvalidity .. "-turn")
  end,
})

-- AI（限定技）：弃最多的一组同名牌（不含【桃】），组内至少 2 张，或 1 张就能击杀残血敌人时发动；
-- 伤害优先给体力低的敌人，每人分到恰好够击杀的点数
local function zhengongEnemies(ai)
  local enemies = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
  table.sort(enemies, function(a, b) return a.hp < b.hp end)
  return enemies
end
tj294__zhengong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local enemies = zhengongEnemies(ai)
    if #enemies == 0 then return nil end
    local groups = {}
    for _, id in ipairs(ai:getEnabledCards()) do
      local c = Fk:getCardById(id)
      if c.trueName ~= "peach" and table.contains(ai.player:getCardIds("h"), id) then
        groups[c.trueName] = groups[c.trueName] or {}
        table.insert(groups[c.trueName], id)
      end
    end
    local best
    for _, ids in pairs(groups) do
      if not best or #ids > #best then best = ids end
    end
    if not best then return nil end
    if #best >= 2 or enemies[1].hp <= 1 then
      return { best, {} }, 100 * #best
    end
  end,
})
tj294__zhengong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local x = tonumber((ai.data[2] or ""):split(":")[4]) or 1
    local ret, sum = {}, 0
    for _, p in ipairs(zhengongEnemies(ai)) do
      if #ret >= x or sum >= x then break end
      table.insert(ret, p)
      sum = sum + math.max(p.hp, 1)
    end
    if #ret == 0 then
      return { ai:getEnabledTargets()[1] }, 0
    end
    return ret, 1
  end,
})
tj294__zhengong:addAI(Fk.Ltk.AI.newNumberStrategy {
  choose_interaction = function(self, ai)
    local data = ai.data[4]
    local parts = (ai.data[2] or ""):split(":")
    local to = tonumber(parts[3]) and ai.room:getPlayerById(tonumber(parts[3]))
    if not to then return data.max, 0 end
    if not ai:isEnemy(to) then return data.min, 0 end
    return math.max(data.min, math.min(data.max, to.hp)), 1
  end,
})

return tj294__zhengong
