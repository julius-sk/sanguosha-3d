-- General: 界李典 (tj020__jielidian)
-- Skill: 恂恂 (tj020__xunxun)
-- adapted from standard_ex/pkg/general/skills/xunxun.lua

local xunxun = fk.CreateSkill{
  name = "tj020__xunxun",
}

Fk:loadTranslationTable{
  ["tj020__xunxun"] = "恂恂",
  [":tj020__xunxun"] = "准备阶段开始时，你可以观看牌堆顶的四张牌用任意手牌替换之，然后将其中两张牌以任意顺序置于牌堆顶，其余以任意顺序置于牌堆底。",

  ["#tj020__xunxun-exchange"] = "恂恂：你可以用任意张手牌替换牌堆顶的牌",
  ["#tj020__xunxun"] = "恂恂：选择两张卡牌置于牌堆顶，其余置于牌堆底",
}

xunxun:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xunxun.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local top4 = room:getNCards(4)
    if not player:isKongcheng() then
      local result = room:askToArrangeCards(player, {
        skill_name = xunxun.name,
        card_map = {
          "Top", top4,
          "$Hand", player:getCardIds("h"),
        },
        prompt = "#tj020__xunxun-exchange",
      })
      -- only swap when something actually changed
      if table.find(result[1], function(id) return not table.contains(top4, id) end) then
        room:swapCardsWithPile(player, result[1], result[2], xunxun.name, "Top")
        if player.dead then return end
      end
    end
    local ret = room:askToArrangeCards(player, {
      skill_name = xunxun.name,
      card_map = {room:getNCards(4), "Bottom", "Top"},
      prompt = "#tj020__xunxun",
      free_arrange = true,
      max_limit = {4, 2},
      min_limit = {0, 2},
    })
    local top, bottom = ret[2], ret[1]
    for i = #top, 1, -1 do
      table.removeOne(room.draw_pile, top[i])
      table.insert(room.draw_pile, 1, top[i])
    end
    for i = 1, #bottom, 1 do
      table.removeOne(room.draw_pile, bottom[i])
      table.insert(room.draw_pile, bottom[i])
    end
    room:syncDrawPile()
    room:sendLog{
      type = "#GuanxingResult",
      from = player.id,
      arg = #top,
      arg2 = #bottom,
    }
  end,
})

-- 只是整理牌堆顶，没有代价：总是发动（排列本身走引擎默认）
xunxun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return xunxun
