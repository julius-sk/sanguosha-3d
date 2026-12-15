-- General: 曹髦 (tj062__caomao)
-- Skill: 放逐 (tj062__fangzhu)
-- adapted from mobile/pkg/mobile_lxxh/skills/fangzhu.lua (GPL-3.0)
local fangzhu = fk.CreateSkill {
  name = "tj062__fangzhu",
  tags = { Skill.Permanent },
}

Fk:loadTranslationTable{
  ["tj062__fangzhu"] = "放逐",
  [":tj062__fangzhu"] = "持恒技，出牌阶段限一次，你可以选择一项，令一名其他角色执行（不能选择上个出牌阶段发动选择的目标）：1.直到其下回合结束，其不能使用非锦囊手牌；2.直到其下回合结束，其武将技能失效。",

  ["#tj062__fangzhu"] = "放逐：你可以选择一名角色，对其进行限制",
  ["@tj062__fangzhu_limit"] = "放逐限",
  ["@@tj062__fangzhu_skill_nullified"] = "放逐 技能失效",
  ["tj062__fangzhu_only_trick"] = "只可使用锦囊牌",
  ["tj062__fangzhu_nullify_skill"] = "武将技能失效",
}

fangzhu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj062__fangzhu",
  card_num = 0,
  target_num = 1,
  interaction = UI.ComboBox { choices = {
      "tj062__fangzhu_only_trick",
      "tj062__fangzhu_nullify_skill",
    } },
  can_use = function(self, player)
    return player:usedSkillTimes(fangzhu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and
      player:getMark("tj062__fangzhu_target") ~= to_select.id and
      player:getMark("tj062__fangzhu_target-turn") ~= to_select.id
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if player:getMark("tj062__fangzhu_target-turn") ~= 0 then
      room:setPlayerMark(player, "tj062__fangzhu_target-turn", 0)
    end
    room:setPlayerMark(player, "tj062__fangzhu_target", target.id)

    local choice = self.interaction.data
    if choice == "tj062__fangzhu_only_trick" then
      room:setPlayerMark(target, "@tj062__fangzhu_limit", "trick_char")
    elseif choice == "tj062__fangzhu_nullify_skill" then
      room:setPlayerMark(target, "@@tj062__fangzhu_skill_nullified", 1)
    end
  end,
})
fangzhu:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("tj062__fangzhu_target") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local fangzhuTarget = player:getMark("tj062__fangzhu_target")
    room:setPlayerMark(player, "tj062__fangzhu_target", 0)
    room:setPlayerMark(player, "tj062__fangzhu_target-turn", fangzhuTarget)
  end,
})
fangzhu:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and
      table.find({ "@tj062__fangzhu_limit", "@@tj062__fangzhu_skill_nullified" }, function(markName)
        return player:getMark(markName) ~= 0
      end)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, markName in ipairs({ "@tj062__fangzhu_limit", "@@tj062__fangzhu_skill_nullified" }) do
      room:setPlayerMark(player, markName, 0)
    end
  end,
})
fangzhu:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local typeLimited = player:getMark("@tj062__fangzhu_limit")
    if type(typeLimited) == "string" and typeLimited ~= card:getTypeString() .. "_char" then
      local subcards = card:isVirtual() and card.subcards or {card.id}
      return #subcards > 0 and table.every(subcards, function(id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})
fangzhu:addEffect("invalidity", {
  invalidity_func = function(self, from, skill)
    return
      from:getMark("@@tj062__fangzhu_skill_nullified") > 0 and skill:isPlayerSkill(from, true)
  end
})

-- AI：对手牌+体力最多的敌人发动，令其武将技能失效
fangzhu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() + p.hp > best:getHandcardNum() + best.hp) then best = p end
    end
    if best then return { {}, { best }, "tj062__fangzhu_nullify_skill" }, 100 end
  end,
})

return fangzhu
