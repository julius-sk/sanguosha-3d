-- General: 界马谡 (tj120__jiemasu) / Skill: 心战
-- 效果在 ../xinzhan_util.lua（adapted from yj/pkg/yj2011/skills/xinzhan.lua, GPL-3.0）
-- 判断（待用户确认）：「准备阶段和结束阶段二选一」＝每回合只能在你的准备阶段或结束阶段之一发动一次；
--   制蛮引发的心战不占这个次数。
local X = require "packages.tujian.pkg.part12.xinzhan_util"

local xinzhan = fk.CreateSkill {
  name = "tj120__xinzhan",
}

Fk:loadTranslationTable{
  ["tj120__xinzhan"] = "心战",
  [":tj120__xinzhan"] = "准备阶段和结束阶段二选一，你可以观看牌堆顶的五张牌，然后展示其中任意数量的一种花色的牌，获得所有你以此法展示的牌，将其余任意数量的牌与另一名角色随机等量的手牌交换并置于牌堆顶。",
}

xinzhan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xinzhan.name) and
      (player.phase == Player.Start or player.phase == Player.Finish) and
      player:usedSkillTimes(xinzhan.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    X.resolve(player)
  end,
})

-- AI：总是发动；拿五张里最多的花色的全部；自己准备阶段时把剩下的牌尽量多地换给手牌最多的敌人
-- （换来的牌放牌堆顶，接着自己摸牌阶段摸到），其他时候不交换。
xinzhan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
xinzhan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = table.filter(ai.data[1], function(c) return c ~= "Cancel" end)
    local area = ai.room.processing_area
    local cnt = {}
    for i = math.max(1, #area - 4), #area do
      local s = Fk:getCardById(area[i]):getSuitString(true)
      cnt[s] = (cnt[s] or 0) + 1
    end
    table.sort(choices, function(a, b) return (cnt[a] or 0) > (cnt[b] or 0) end)
    return { choices[1] }, 1
  end,
})
xinzhan:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    local ids = {}
    for _, area in ipairs(ai.data.data) do table.insertTable(ids, area[2]) end
    return table.slice(ids, 1, (ex.max or #ids) + 1), 1
  end,
})
xinzhan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local player = ai.player
    if player.phase ~= Player.Start or player.room.current ~= player then return {}, 0 end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #tos == 0 then return {}, 0 end
    table.sort(tos, function(a, b) return a:getHandcardNum() > b:getHandcardNum() end)
    return { tos[1] }, 1
  end,
})

return xinzhan
