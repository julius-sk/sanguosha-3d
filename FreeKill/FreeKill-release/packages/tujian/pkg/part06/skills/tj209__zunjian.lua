-- General: tj209__xingzhugejin (星诸葛瑾)  Skill: tj209__zunjian (尊谏)
-- adapted from tenyear/tenyear_star/skills/zunjian.lua
local zunjian = fk.CreateSkill {
  name = "tj209__zunjian",
}

Fk:loadTranslationTable{
  ["tj209__zunjian"] = "尊谏",
  [":tj209__zunjian"] = "出牌阶段每种花色限一次，你可以弃置一种已有花色的所有手牌并令一名角色摸X张牌（X为你弃牌后手牌中缺少的花色数），然后若其手牌数为全场唯一最多，其可交给你至多两张手牌；若其体力值为全场唯一最少，你可令其回复一点体力。",

  ["#tj209__zunjian"] = "尊谏：弃置一种花色的所有手牌，令一名角色摸你手牌缺少花色数张牌",
  ["@tj209__zunjian-phase"] = "尊谏",
  ["#tj209__zunjian-recover"] = "尊谏：是否令 %dest 回复1点体力？",
  ["#tj209__zunjian-give"] = "尊谏：你可以交给 %src 至多两张手牌",

}

local all_suits = { "log_spade", "log_heart", "log_club", "log_diamond" }

zunjian:addEffect("active", {
  anim_type = "support",
  prompt = "#tj209__zunjian",
  interaction = function (self, player)
    local all_choices = table.simpleClone(all_suits)
    local choices = {}
    for _, suit in ipairs(all_suits) do
      if not table.contains(player:getTableMark("@tj209__zunjian-phase"), suit) and
        table.find(player:getCardIds("h"), function (id)
          return Fk:getCardById(id):getSuitString(true) == suit and not player:prohibitDiscard(id)
        end) then
        table.insert(choices, suit)
      end
    end
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return #player:getTableMark("@tj209__zunjian-phase") < 4 and
      table.find(player:getCardIds("h"), function (id)
        return not table.contains(player:getTableMark("@tj209__zunjian-phase"), Fk:getCardById(id):getSuitString(true)) and
          not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "@tj209__zunjian-phase", self.interaction.data)
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getSuitString(true) == self.interaction.data and not player:prohibitDiscard(id)
    end)
    room:throwCard(cards, zunjian.name, player, player)
    if target.dead then return end
    local suits = table.simpleClone(all_suits)
    for _, id in ipairs(player:getCardIds("h")) do
      table.removeOne(suits, Fk:getCardById(id):getSuitString(true))
    end
    if #suits > 0 then
      target:drawCards(#suits, zunjian.name)
    end
    if player.dead or target.dead then return end
    if table.every(room:getOtherPlayers(target, false), function (p)
        return target:getHandcardNum() > p:getHandcardNum()
      end) then
      if target ~= player then
        cards = room:askToCards(target, {
          min_num = 1,
          max_num = 2,
          include_equip = false,
          skill_name = zunjian.name,
          prompt = "#tj209__zunjian-give:"..player.id,
          cancelable = true,
        })
        if #cards > 0 then
          room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, zunjian.name, nil, false, target)
        end
      end
    end
    if player.dead or target.dead then return end
    if target:isWounded() and table.every(room:getOtherPlayers(target, false), function (p)
        return target.hp < p.hp
      end) and room:askToSkillInvoke(player, {
        skill_name = zunjian.name,
        prompt = "#tj209__zunjian-recover::" .. target.id,
      }) then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = zunjian.name,
      }
    end
  end
})

-- AI: pick the suit + friend (self included) where "discard that suit, friend draws X" nets the most
zunjian:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 2,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      -- the "give back up to two cards" prompt inside on_use lands here first: pass it on (default: keep them)
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return end
    local player = ai.player
    local best, best_val = nil, 0
    for _, suit in ipairs(spec.choices or {}) do
      local discards, left = {}, {}
      for _, id in ipairs(player:getCardIds("h")) do
        local s = Fk:getCardById(id):getSuitString(true)
        if s == suit and not player:prohibitDiscard(id) then
          table.insert(discards, id)
        else
          table.insertIfNeed(left, s)
        end
      end
      table.removeOne(left, "log_nosuit")
      local x = 4 - #left
      for _, p in ipairs(ai.room.alive_players) do
        if ai:isFriend(p) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:throwCard(discards, self.skill_name, player, player)
            logic:drawCards(p, x, self.skill_name)
          end)
          if v > best_val then best, best_val = { {}, { p }, suit }, v end
        end
      end
    end
    if best then ai.handler:update("Interaction", "1", "update", best[3]) end
    return best, best_val
  end,
})
-- the optional heal at the end: only for friends
zunjian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isFriend(to)
  end,
})

return zunjian
