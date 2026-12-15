-- General: tj278__weidongzhuo (威董卓)  Skill: 暴威
-- original（主公技的势力判断参考 standard 的主公技写法）

local baowei = fk.CreateSkill {
  name = "tj278__baowei",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj278__baowei"] = "暴威",
  [":tj278__baowei"] = "主公技，当其他群势力造成伤害后，你可以进行判定，若为♠，你获得此牌并可以使用一张牌。",

  ["#tj278__baowei-invoke"] = "暴威：%dest 造成了伤害，你可以进行判定，若为♠你获得判定牌并可以使用一张牌",
  ["#tj278__baowei-use"] = "暴威：你可以使用一张牌",
}

baowei:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target and target ~= player and target.kingdom == "qun" and player:hasSkill(baowei.name)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = baowei.name,
      prompt = "#tj278__baowei-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = baowei.name,
      pattern = ".|.|spade",
    }
    room:judge(judge)
    if player.dead or not judge.card or judge.card.suit ~= Card.Spade then return end
    if room:getCardArea(judge.card) == Card.DiscardPile then
      room:obtainCard(player, judge.card, true, fk.ReasonJustMove, player, baowei.name)
    end
    if player.dead then return end
    room:askToPlayCard(player, {
      skill_name = baowei.name,
      prompt = "#tj278__baowei-use",
      cancelable = true,
      extra_data = { bypass_times = true, extraUse = true },
    })
  end,
})

baowei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return baowei
