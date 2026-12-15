-- General: 界朱治 (tj226__jiezhuzhi) / Skill: 守勋
-- original
local shouxun = fk.CreateSkill {
  name = "tj226__shouxun",
}

Fk:loadTranslationTable{
  ["tj226__shouxun"] = "守勋",
  [":tj226__shouxun"] = "一名角色的回合开始时，若其手牌数不大于体力上限，你可以令其选择一项：1.将手牌摸至体力上限（至多摸五张），然后本回合出牌阶段内使用【杀】的次数上限-1；2.本回合使用牌被抵消后，你摸一张牌。",

  ["#tj226__shouxun-invoke"] = "守勋：是否令 %dest 选择一项（摸牌至体力上限，或其本回合使用牌被抵消后你摸牌）？",
  ["#tj226__shouxun-choice"] = "守勋：请选择一项（%src 发动）",
  ["tj226__shouxun_draw"] = "将手牌摸至体力上限（至多摸五张），本回合出牌阶段使用【杀】次数上限-1",
  ["tj226__shouxun_offset"] = "本回合你使用牌被抵消后，%src 摸一张牌",
  ["@@tj226__shouxun-turn"] = "守勋",
}

shouxun:addEffect(fk.TurnStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shouxun.name) and not target.dead and target:getHandcardNum() <= target.maxHp
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shouxun.name,
      prompt = "#tj226__shouxun-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(target, {
      choices = { "tj226__shouxun_draw", "tj226__shouxun_offset:"..player.id },
      skill_name = shouxun.name,
      prompt = "#tj226__shouxun-choice:"..player.id,
    })
    if choice == "tj226__shouxun_draw" then
      local n = math.min(5, target.maxHp - target:getHandcardNum())
      if n > 0 then
        target:drawCards(n, shouxun.name)
      end
      if not target.dead then
        room:addPlayerMark(target, "tj226__shouxun_minus-turn", 1)
      end
    else
      room:setPlayerMark(target, "@@tj226__shouxun-turn", 1)
      room:addTableMarkIfNeed(player, "tj226__shouxun_offset-turn", target.id)
    end
  end,
})

shouxun:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target and not player.dead and data.isCancellOut and
      table.contains(player:getTableMark("tj226__shouxun_offset-turn"), target.id)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, shouxun.name)
  end,
})

shouxun:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase and player.phase == Player.Play then
      return -player:getMark("tj226__shouxun_minus-turn")
    end
  end,
})

-- AI (me): offer it to friends only (both options help them or me).
shouxun:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[2] or ""):split(":"))[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to and ai:isFriend(to) or false
  end,
})
-- AI (the chosen player): draw when it gains 2+ cards, or 1+ when the source is not a friend; else let the source draw.
shouxun:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local id = tonumber(((ai.data[6] or ""):split(":"))[2] or "")
    local src = id and ai.room:getPlayerById(id)
    local gain = math.min(5, player.maxHp - player:getHandcardNum())
    if gain >= 2 or (gain >= 1 and not (src and ai:isFriend(src))) then
      return { "tj226__shouxun_draw" }, 1
    end
    for _, c in ipairs(choices) do
      if c:startsWith("tj226__shouxun_offset") then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return shouxun
