-- General: 程昱 (tj038__chengyu) / Skill: 贲育
-- original；延迟拼点用 utility 包的 Utility.delayedPindian（FreeKill community package, GPL-3.0）
-- 判断（待用户确认）：
--   * 「即时牌」＝基本牌和普通锦囊；摸牌数＝此牌牌名字数；
--   * 「每名角色的回合限一次」＝每个回合限一次；
--   * 延迟拼点按 utility 包的通用规则：双方各扣置一张手牌；若本回合结束时对方还没有使用过牌，拼点牌进入弃牌堆，不再结算；
--   * 公开时此牌点数在两张拼点牌点数之间（含两端）则你对其造成 2 点伤害；不比较输赢。
local U = require "packages.utility.utility"

local benyu = fk.CreateSkill {
  name = "tj038__benyu",
}

Fk:loadTranslationTable{
  ["tj038__benyu"] = "贲育",
  [":tj038__benyu"] = "每名角色的回合限一次。当你使用即时牌结算结束时，你可以摸该即时牌牌名字数张牌，然后你选择一名其他角色并与其延迟拼点。当其下一次使用牌结算结束后公开结果，若此牌的点数不大于其中一张拼点牌且不小于另一张，你对其造成两点伤害。",

  ["#tj038__benyu-invoke"] = "贲育：你可以摸%arg张牌，然后与一名其他角色延迟拼点",
  ["#tj038__benyu-choose"] = "贲育：选择一名其他角色与其延迟拼点（其下次用牌后公开，点数在两张拼点牌之间则受到2点伤害）",
  ["@@tj038__benyu"] = "贲育 拼点",
}

local TAG = "tj038__benyu_pending"

benyu:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(benyu.name) and
      player:usedSkillTimes(benyu.name, Player.HistoryTurn) == 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = benyu.name,
      prompt = "#tj038__benyu-invoke:::" .. data.card:getNameLength(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(data.card:getNameLength(), benyu.name)
    if player.dead or player:isKongcheng() then return end
    local pending = room:getTag(TAG) or {}
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p) and not pending[p.id]
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = benyu.name,
      prompt = "#tj038__benyu-choose",
      cancelable = false,
    })[1]
    if not to then return end
    local pd = U.delayedPindian(player, { to }, benyu.name)
    pending = room:getTag(TAG) or {}
    pending[to.id] = pd
    room:setTag(TAG, pending)
    room:setPlayerMark(to, "@@tj038__benyu", 1)
    local turn = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    local function cleanup()
      local t = room:getTag(TAG) or {}
      if t[to.id] == pd then
        t[to.id] = nil
        room:setTag(TAG, t)
        room:setPlayerMark(to, "@@tj038__benyu", 0)
        U.delayedPindianCleaner(pd)
      end
    end
    if turn then
      turn:addCleaner(cleanup)
    end
  end,
})

benyu:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local pending = player.room:getTag(TAG)
    local pd = pending and pending[target.id]
    return pd and pd.from == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pending = room:getTag(TAG)
    local pd = pending[target.id]
    pending[target.id] = nil
    room:setTag(TAG, pending)
    room:setPlayerMark(target, "@@tj038__benyu", 0)
    pd = U.delayedPindianDisplay(pd)
    U.delayedPindianCleaner(pd)
    local a = pd.fromCard and pd.fromCard.number
    local b = pd.results[target] and pd.results[target].toCard and pd.results[target].toCard.number
    local n = data.card.number
    if a and b and n and n > 0 and n >= math.min(a, b) and n <= math.max(a, b) and
      not player.dead and not target.dead then
      room:damage{ from = player, to = target, damage = 2, skillName = benyu.name }
    end
  end,
})

-- AI：总是发动（摸牌）；延迟拼点选手牌最少的敌人
benyu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
benyu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:getEnabledTargets()
    if #tos == 0 then return {}, 0 end
    local enemies = table.filter(tos, function(p) return ai:isEnemy(p) end)
    if #enemies > 0 then tos = enemies end
    table.sort(tos, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    return { tos[1] }, 1
  end,
})

return benyu
