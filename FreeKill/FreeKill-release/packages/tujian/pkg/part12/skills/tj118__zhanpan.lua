-- General: 界马岱 (tj118__jiemadai) / Skill: 斩叛
-- original
-- 判断（待用户确认）：
--   * 「本回合从牌堆获得的牌数」＝本回合从牌堆进入其手牌的牌数（摸牌和从牌堆检索都算）；
--   * 「不同种类的任意【杀】」：普通/火/雷/冰/毒五种，每张由你依次选一种没选过的，所以 X 最多按 5 算；
--     这些【杀】无距离限制、不计次数；X 为 0 时不能发动（不消耗限定技）。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local zhanpan = fk.CreateSkill {
  name = "tj118__zhanpan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj118__zhanpan"] = "斩叛",
  [":tj118__zhanpan"] = "限定技，一名其他角色的回合结束时，你可以视为对其使用X张不同种类的任意【杀】（X为该角色本回合从牌堆获得的牌数除以其体力上限的整数商）",

  ["#tj118__zhanpan-invoke"] = "斩叛：你可以视为对 %dest 使用%arg张不同种类的【杀】",
  ["#tj118__zhanpan-kind"] = "斩叛：选择第%arg张【杀】的种类",
}

local function gained(room, target)
  local n = 0
  room.logic:getEventsOfScope(GameEvent.MoveCards, 999, function(e)
    for _, move in ipairs(e.data) do
      if move.to == target and move.toArea == Card.PlayerHand then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.DrawPile then n = n + 1 end
        end
      end
    end
  end, Player.HistoryTurn)
  return n
end

local function getX(room, target)
  if target.maxHp <= 0 then return 0 end
  return math.min(gained(room, target) // target.maxHp, #U12.slashKinds())
end

zhanpan:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(zhanpan.name) and not target.dead and
      player:usedSkillTimes(zhanpan.name, Player.HistoryGame) == 0 and getX(player.room, target) > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
        skill_name = zhanpan.name,
        prompt = "#tj118__zhanpan-invoke::" .. target.id .. ":" .. getX(player.room, target),
      }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = getX(room, target)
    local left = U12.slashKinds()
    for i = 1, x do
      if player.dead or target.dead or #left == 0 then return end
      local kind = room:askToChoice(player, {
        choices = table.simpleClone(left),
        skill_name = zhanpan.name,
        prompt = "#tj118__zhanpan-kind:::" .. i,
      })
      table.removeOne(left, kind)
      local card = Fk:cloneCard(kind)
      card.skillName = zhanpan.name
      if not player:isProhibited(target, card) then
        room:useVirtualCard(kind, nil, player, target, zhanpan.name, true)
      end
    end
  end,
})

-- AI：限定技只对敌人发动；每张【杀】的种类推演收益取最高（如对藤甲用火杀）。
zhanpan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3])
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isEnemy(to)
  end,
})

zhanpan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getCurrent()
    local best, best_v = choices[1], -100000
    if to and not to.dead then
      for _, name in ipairs(choices) do
        if Fk.all_card_types[name] then
          local card = Fk:cloneCard(name)
          card.skillName = self.skill_name
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { to }, card = card }
          end)
          if v > best_v then best, best_v = name, v end
        end
      end
    end
    return { best }, 1
  end,
})

return zhanpan
