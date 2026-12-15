-- 李昭仪 (tj182__lizhaoyi) / 娴辅 (tj182__xianfu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xianfu.lua (FreeKill community package, GPL-3.0)

local xianfu = fk.CreateSkill {
  name = "tj182__xianfu",
}

Fk:loadTranslationTable{
  ["tj182__xianfu"] = "娴辅",
  [":tj182__xianfu"] = "每回合限一次，当你成为牌的目标时，你可以跳过你下回合的一个主要阶段，令此牌对你无效，然后你与“明节”角色互相观看对方的手牌并可以获得其中至多三张牌。",

  ["#tj182__xianfu-choice"] = "娴辅：是否跳过你下回合的阶段并与%dest交换至多三张手牌，令%arg对你无效？",
  ["#tj182__xianfu-cards"] = "娴辅：你可以获得%dest的至多3张手牌",

}

xianfu:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  max_turn_use_time = 1,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xianfu.name) and self:withinTimesLimit(player) and
      #player:getTableMark(xianfu.name) < 4 then
      local to = player:getMark("tj182__mingjie")
      return to ~= 0 and not to.dead
    end
  end,
  on_cost = function(self, event, target, player, data)
    local to = player:getMark("tj182__mingjie")
    local choices = { "phase_judge", "phase_draw", "phase_play", "phase_discard" }
    for _, phase in ipairs(player:getTableMark(xianfu.name)) do
      table.removeOne(choices, Util.PhaseStrMapper(phase))
    end
    local choice = player.room:askToChoice(player, {
      choices = choices,
      skill_name = xianfu.name,
      prompt = "#tj182__xianfu-choice::" .. to.id .. ":" .. data.card:toLogString(),
      cancelable = true
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { to }, extra_data = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:addTableMark(player, xianfu.name, Util.PhaseStrMapper(dat.extra_data))
    data:setNullified(player)

    local to = dat.tos[1]

    local req = Request:new({ player, to }, "AskForPoxi")
    req.focus_text = xianfu.name
    req.receive_decode = false

    req:setData(player, {
      type = "AskForCardsChosen",
      data = { { to.general, to:getCardIds("h") } },
      extra_data = {
        to = to.id,
        min = 1,
        max = 3,
        skillName = xianfu.name,
        prompt = "#tj182__xianfu-cards::"..to.id,
        pattern = ".",
      },
      cancelable = true,
    })

    req:setData(to, {
      type = "AskForCardsChosen",
      data = { { player.general, player:getCardIds("h") } },
      extra_data = {
        to = player.id,
        min = 1,
        max = 3,
        skillName = xianfu.name,
        prompt = "#tj182__xianfu-cards::"..player.id,
        pattern = ".",
      },
      cancelable = true,
    })

    req:ask()
    local ids1 = req:getResult(player)
    if ids1 == "" then
      ids1 = {}
    end
    local ids2 = req:getResult(to)
    if ids2 == "" then
      ids2 = {}
    end
    if #ids1 > 0 or #ids2 > 0 then
      room:swapCards(player, {
        {player, ids2},
        {to, ids1}
      }, xianfu.name)
    end
  end,
})

xianfu:addEffect(fk.EventPhaseChanging, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and not data.skipped and player:hasSkill(xianfu.name) and
      table.contains(player:getTableMark(xianfu.name), data.phase)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    --神秘设定，是通过发动明节摸牌来恢复选项的
    --现象1：同时中兵乐，且娴辅跳出牌，此时因为没有“出牌阶段开始前”，娴辅不会发动，但是能重置选项
    --现象2：发动娴辅跳阶段时因滤心失去体力至1点且缠怨的情况下，选项不会恢复
    --现象3：出牌阶段发动娴辅选跳出牌，结束出牌阶段时因观微获得额外出牌阶段，此阶段会因娴辅被跳过，但是不会重置选项
    --if data.reason == "game_rule" then
    --  player.room:removeTableMark(player, xianfu.name, data.phase)
    --end
    data.skipped = true
  end,
})

xianfu:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, xianfu.name, 0)
end)

-- AI：只挡非友方的有害牌（伤害牌、延时锦囊、顺手/过河）。跳过的阶段按代价从小到大：
--     判定、弃牌（几乎无代价，且“明节”会令双方各摸两张）→ 摸牌（只在体力 ≤2 时）；从不跳出牌阶段。
--     （之后的互看手牌换牌走 AskForCardsChosen，引擎还不支持按技能写策略，用默认。）
xianfu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not (use and use.card) or (use.from and ai:isFriend(use.from)) then return { "Cancel" }, 0 end
    local card = use.card
    if not (card.is_damage_card or card.sub_type == Card.SubtypeDelayedTrick or
      table.contains({ "snatch", "dismantlement" }, card.trueName)) then
      return { "Cancel" }, 0
    end
    for _, c in ipairs({ "phase_judge", "phase_discard", "phase_draw" }) do
      if table.contains(choices, c) and (c ~= "phase_draw" or ai.player.hp <= 2) then return { c }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

return xianfu
