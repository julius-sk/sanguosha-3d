
local jizhou = fk.CreateSkill {
  name = "ofl_qg__jizhou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["ofl_qg__jizhou"] = "疾咒",
  [":ofl_qg__jizhou"] = "锁定技，敌方角色的出牌阶段结束时，你进行一次判定，然后其选择一项："..
  "1.弃置任意张点数之和大于判定结果的牌，若弃置的牌超过两张，你获得一枚“噬”标记；2.失去1点体力。",

  ["#ofl_qg__jizhou-discard"] = "疾咒：弃置任意张点数之和大于%arg的牌，否则失去1点体力",
}

jizhou:addAuxActiveSkill("#ofl_qg__jizhou_active", {
  min_card_num = 1,
  target_num = 0,
  card_filter = function (self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  feasible = function (self, player, selected, selected_cards, card)
    local n = 0
    for _, id in ipairs(selected_cards) do
      n = n + Fk:getCardById(id).number
    end
    return n > self.num
  end
})

jizhou:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jizhou.name) and target:isEnemy(player) and target.phase == Player.Play and
      not target.dead
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = jizhou.name,
      pattern = ".",
    }
    room:judge(judge)
    if judge.card and not target.dead then
      local success, dat = room:askToUseActiveSkill(target, {
        skill_name = "#ofl_qg__jizhou_active",
        prompt = "#ofl_qg__jizhou-discard:::"..judge.card.number,
        cancelable = true,
        extra_data = {
          num = judge.card.number,
        },
      })
      if success and dat then
        room:throwCard(dat.cards, jizhou.name, target, target)
        if #dat.cards > 2 and player:hasSkill("ofl_qg__danshi", true) then
          room:addPlayerMark(player, "@ofl_qg__danshi", 1)
        end
      else
        room:loseHp(target, 1, jizhou.name)
      end
    end
  end,
})

return jizhou
