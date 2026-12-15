-- General: 管辂 (tj043__guanlu) / Skill: 推演
-- adapted from tenyear/pkg/tenyear_huicui/skills/busuan.lua (FreeKill community package, GPL-3.0)
-- 判断（待用户确认）：
--   * 记录可以累积（多次推演同一角色）；摸牌阶段少摸 min(记录数, 本应摸的牌数) 张，移去同样多条最早的记录，
--     每条记录从弃牌堆或牌堆随机获得一张同名牌（先找弃牌堆，同官方卜算）；找不到就没有；
--   * 「若记录的牌包含延时锦囊，你失去一点体力」在兑现时结算：兑现的记录里有延时锦囊，记录者失去 1 点体力（每次兑现一次）。
local U = require "packages.utility.utility"

local tuiyan = fk.CreateSkill {
  name = "tj043__tuiyan",
}

Fk:loadTranslationTable{
  ["tj043__tuiyan"] = "推演",
  [":tj043__tuiyan"] = "出牌阶段限一次，你可以选择一名其他角色并选择至多两种不同的非装备牌的卡牌名称，令其记录之。该角色于摸牌阶段摸牌时，少摸记录数张牌并移去等量记录，从牌堆或弃牌堆中获得记录的卡牌名称的牌。若记录的牌包含延时锦囊，你失去一点体力。",

  ["#tj043__tuiyan"] = "推演：选择一名其他角色，为其记录至多两种非装备牌名",
  ["#tj043__tuiyan-choose"] = "推演：选择至多两种非装备牌名，令 %dest 记录",
  ["@tj043__tuiyan"] = "推演",
}

local REC = "tj043__tuiyan_rec" -- { {name, from_id}, ... }

local function refresh(room, p)
  local rec = p:getTableMark(REC)
  room:setPlayerMark(p, "@tj043__tuiyan", #rec > 0 and table.map(rec, function(r) return r[1] end) or 0)
end

tuiyan:addEffect("active", {
  anim_type = "control",
  prompt = "#tj043__tuiyan",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tuiyan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local names = Fk:getAllCardNames("btd")
    local choices = U.askForChooseCardNames(room, player, names, 1, 2, tuiyan.name,
      "#tj043__tuiyan-choose::" .. target.id, names, false)
    local rec = table.simpleClone(target:getTableMark(REC))
    for _, n in ipairs(choices) do
      table.insert(rec, { n, player.id })
    end
    room:setPlayerMark(target, REC, rec)
    refresh(room, target)
  end,
})

tuiyan:addEffect(fk.DrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and #player:getTableMark(REC) > 0 and data.n > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local rec = table.simpleClone(player:getTableMark(REC))
    local k = math.min(#rec, data.n)
    data.n = data.n - k
    local used = {}
    for i = 1, k do
      table.insert(used, table.remove(rec, 1))
    end
    room:setPlayerMark(player, REC, #rec > 0 and rec or 0)
    refresh(room, player)
    local cards = {}
    local discard_pile = table.simpleClone(room.discard_pile)
    local draw_pile = table.simpleClone(room.draw_pile)
    local losers = {}
    for _, r in ipairs(used) do
      local name = r[1]
      local ids = table.filter(discard_pile, function(id) return Fk:getCardById(id).name == name end)
      local pile = discard_pile
      if #ids == 0 then
        ids = table.filter(draw_pile, function(id) return Fk:getCardById(id).name == name end)
        pile = draw_pile
      end
      if #ids > 0 then
        local id = table.random(ids)
        table.insert(cards, id)
        table.removeOne(pile, id)
      end
      if Fk:cloneCard(name).sub_type == Card.SubtypeDelayedTrick then
        table.insertIfNeed(losers, r[2])
      end
    end
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        skillName = tuiyan.name,
        moveVisible = false,
      })
    end
    for _, pid in ipairs(losers) do
      local p = room:getPlayerById(pid)
      if p and not p.dead then
        room:loseHp(p, 1, tuiyan.name)
      end
    end
  end,
})

-- AI：只推演队友（他人）。牌名：队友受伤先记【桃】，再按 无中生有/桃/杀/酒/闪 补满两种；不记延时锦囊（记录者会失去体力）。
-- 记牌名走 U.askForChooseCardNames（CustomDialog），由 newChooseCardNamesStrategy 处理（引擎补丁，见 ai-guide §2.9(e)）。
tuiyan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p ~= ai.player and ai:isFriend(p) then
        local v = 40 + (p:isWounded() and 40 or 0) - #p:getTableMark(REC) * 20
        if v > best_val then best, best_val = { {}, { p } }, v end
      end
    end
    return best, best_val
  end,
})

tuiyan:addAI(Fk.Ltk.AI.newChooseCardNamesStrategy {
  choose_names = function(self, ai)
    local prop = ai.data.component.model.prop
    local pid = tonumber((prop.prompt or ""):match("::(%-?%d+)"))
    local to = pid and ai.room:getPlayerById(pid)
    local function ok(n)
      return table.contains(prop.choices, n) and Fk:cloneCard(n).sub_type ~= Card.SubtypeDelayedTrick
    end
    local pref = { "ex_nihilo", "peach", "slash", "analeptic", "jink" }
    if to and to:isWounded() then table.insert(pref, 1, "peach") end
    local ret = {}
    for _, n in ipairs(pref) do
      if #ret < (prop.maxNum or 2) and ok(n) then table.insertIfNeed(ret, n) end
    end
    if #ret == 0 then
      for _, n in ipairs(prop.choices) do
        if ok(n) then return { n }, 1 end
      end
    end
    return ret, 1
  end,
})

return tuiyan
