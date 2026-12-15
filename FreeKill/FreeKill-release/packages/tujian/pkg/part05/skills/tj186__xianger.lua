-- 魔周瑜 (tj186__mozhouyu) / 香饵 (tj186__xianger)
-- original

local tj186__xianger = fk.CreateSkill {
  name = "tj186__xianger",
  tags = { Skill.Quest },
}

Fk:loadTranslationTable{
  ["tj186__xianger"] = "香饵",
  [":tj186__xianger"] = "使命技，出牌阶段限一次，你可以令一名角色于其下个结束阶段回复2点体力，期间其不能使用点数大于6的牌。失败：若期间其受到的伤害小于2点，你减1点体力上限。",

  ["#tj186__xianger"] = "香饵：令一名角色于其下个结束阶段回复2点体力，期间其不能使用点数大于6的牌",
  ["@tj186__xianger"] = "香饵",
}

-- marks on the target: "tj186__xianger_src" = id of the skill owner, "@tj186__xianger" = "<damage taken>/2"

tj186__xianger:addEffect("active", {
  anim_type = "control",
  prompt = "#tj186__xianger",
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(tj186__xianger.name, Player.HistoryPhase) == 0 and
      player:getQuestSkillState(tj186__xianger.name) == nil
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select:getMark("tj186__xianger_src") == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(target, "tj186__xianger_src", player.id)
    room:setPlayerMark(target, "tj186__xianger_dmg", 0)
    room:setPlayerMark(target, "@tj186__xianger", "0/2")
  end,
})

tj186__xianger:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and player:getMark("tj186__xianger_src") ~= 0 and card.number > 6
  end,
})

-- count damage taken by the marked character
tj186__xianger:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target:getMark("tj186__xianger_src") == player.id
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(target, "tj186__xianger_dmg", data.damage)
    room:setPlayerMark(target, "@tj186__xianger", target:getMark("tj186__xianger_dmg") .. "/2")
  end,
})

tj186__xianger:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Finish and target:getMark("tj186__xianger_src") == player.id
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dmg = target:getMark("tj186__xianger_dmg")
    room:setPlayerMark(target, "tj186__xianger_src", 0)
    room:setPlayerMark(target, "tj186__xianger_dmg", 0)
    room:setPlayerMark(target, "@tj186__xianger", 0)
    if not target.dead and target:isWounded() then
      room:recover{
        who = target,
        num = math.min(2, target:getLostHp()),
        recoverBy = player,
        skillName = tj186__xianger.name,
      }
    end
    if dmg < 2 and not player.dead and player:hasSkill(tj186__xianger.name, true) and
      player:getQuestSkillState(tj186__xianger.name) == nil then
      -- quest failed
      room:updateQuestSkillState(player, tj186__xianger.name, true)
      room:changeMaxHp(player, -1)
    end
  end,
})

-- clean up if the marked character or the owner dies
tj186__xianger:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room.players) do
      if p == player or p:getMark("tj186__xianger_src") == player.id then
        room:setPlayerMark(p, "tj186__xianger_src", 0)
        room:setPlayerMark(p, "tj186__xianger_dmg", 0)
        room:setPlayerMark(p, "@tj186__xianger", 0)
      end
    end
  end,
})

-- AI：只对至少已失去 2 点体力的队友（含自己）用，回 2 点体力值得冒减 1 点上限的风险；
-- 排在出牌阶段最后（对自己用时，本阶段剩下的大点数牌就不能用了）。
tj186__xianger:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.1,
  think = function(self, ai)
    local best, best_lost = nil, 1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and p:getLostHp() > best_lost then best, best_lost = p, p:getLostHp() end
    end
    if not best then return end
    return { {}, { best } }, 100
  end,
})

return tj186__xianger
