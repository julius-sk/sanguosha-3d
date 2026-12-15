-- General: 莫琼树 (tj082__moqiongshu)
-- Skill: 宛蝉 (tj082__wanchan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/wanchan.lua (GPL-3.0)
local tj082__wanchan = fk.CreateSkill {
  name = "tj082__wanchan",
}

Fk:loadTranslationTable{
  ["tj082__wanchan"] = "宛蝉",
  [":tj082__wanchan"] = "出牌阶段限一次，你可以选择一名角色，令其摸X张牌（X为你与其的距离且至多为3），然后其可以使用一张无距离次数限制的基本牌或普通锦囊牌（此牌目标的相邻角色也成为此牌目标）。",

  ["#tj082__wanchan"] = "宛蝉：选择一名角色，令其摸牌并可以使用一张基本牌或普通锦囊牌",
  ["#tj082__wanchan-use"] = "宛蝉：你可以使用一张基本牌或普通锦囊牌（无距离次数限制且额外指定目标相邻角色）",
}

tj082__wanchan:addEffect("active", {
  anim_type = "support",
  prompt = "#tj082__wanchan",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj082__wanchan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local x = player:distanceTo(target)
    if x > 0 then
      room:drawCards(target, math.min(3, x), tj082__wanchan.name)
      if target.dead then return end
    end
    local use = room:askToPlayCard(target, {
      pattern = ".|.|.|.|.|basic,normal_trick",
      skill_name = tj082__wanchan.name,
      prompt = "#tj082__wanchan-use",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        bypass_distances = true,
        extraUse = true,
      },
      skip = true,
    })
    if use then
      use.extra_data = use.extra_data or {}
      use.extra_data.tj082__wanchan = true
      room:useCard(use)
    end
  end,
})

tj082__wanchan:addEffect(fk.AfterCardTargetDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj082__wanchan
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets({bypass_distances = true, bypass_times = true}), function (p)
      return table.find(data.tos, function (q)
        return p:getNextAlive() == q or q:getNextAlive() == p
      end) ~= nil
    end)
    for _, p in ipairs(targets) do
      room:doIndicate(player, {p})
      data:addTarget(p)
    end
  end,
})

-- AI：选离自己最远（摸得最多）的队友，同距离选手牌少的；只有自己可选时不发动（距离0摸不到牌）。
-- 之后对方用不用牌由其自己的出牌 AI 决定。
tj082__wanchan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player, best, bx = ai.player, nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p ~= player and ai:isFriend(p) then
        local x = math.min(3, player:distanceTo(p))
        if x > bx or (x == bx and best and p:getHandcardNum() < best:getHandcardNum()) then
          best, bx = p, x
        end
      end
    end
    if best then return { {}, { best } }, 40 * bx end
  end,
})

return tj082__wanchan
