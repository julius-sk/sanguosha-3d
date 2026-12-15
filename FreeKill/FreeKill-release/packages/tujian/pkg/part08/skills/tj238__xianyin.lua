-- General: 谋葛玄 (tj238__mougexuan) / Skill: 仙隐 (tj238__xianyin)
-- 图鉴原创
local X = require "packages.tujian.pkg.part08.xishu_util"

local xianyin = fk.CreateSkill {
  name = "tj238__xianyin",
}

Fk:loadTranslationTable{
  ["tj238__xianyin"] = "仙隐",
  [":tj238__xianyin"] = "每轮限两次，当其他角色对你使用牌时，你可以选择一项：1.摸一张牌，然后令此牌对你无效；2.弃置该角色的至多两张牌； 3.发动一次“习术”。",

  ["#tj238__xianyin-choice"] = "仙隐：%dest 对你使用%arg，你可以选择一项",
  ["tj238__xianyin_draw"] = "摸一张牌，令此牌对你无效",
  ["tj238__xianyin_discard"] = "弃置其至多两张牌",
  ["tj238__xianyin_xishu"] = "发动一次“习术”",
}

xianyin:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianyin.name) and data.from and data.from ~= player and
      player:usedSkillTimes(xianyin.name, Player.HistoryRound) < 2
  end,
  on_cost = function(self, event, target, player, data)
    local all = { "tj238__xianyin_draw", "tj238__xianyin_discard", "tj238__xianyin_xishu", "Cancel" }
    local choices = { all[1] }
    if not data.from.dead and not data.from:isNude() then table.insert(choices, all[2]) end
    if player:hasSkill("tj238__xishu") and table.find(player:getCardIds("he"), function(id) return X.usable(player, id) end) then
      table.insert(choices, all[3])
    end
    table.insert(choices, "Cancel")
    local choice = player.room:askToChoice(player, {
      choices = choices, all_choices = all, skill_name = xianyin.name,
      prompt = "#tj238__xianyin-choice::" .. data.from.id .. ":" .. data.card:toLogString(),
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "tj238__xianyin_draw" then
      player:drawCards(1, xianyin.name)
      data.use.nullifiedTargets = data.use.nullifiedTargets or {}
      table.insertIfNeed(data.use.nullifiedTargets, player)
    elseif choice == "tj238__xianyin_discard" then
      local from = data.from
      if from.dead or from:isNude() then return end
      local cards = room:askToChooseCards(player, {
        target = from, min = 1, max = 2, flag = "he", skill_name = xianyin.name,
      })
      if #cards > 0 then room:throwCard(cards, xianyin.name, from, player) end
    else
      X.invoke(player)
    end
  end,
})

-- AI：敌人对你用牌时，伤害牌/锦囊选「摸一张并令其无效」，其他牌弃其两张；队友的牌不发动
xianyin:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local id = tonumber(((ai.data[6] or ""):split(":"))[3] or "")
    local from = id and ai.room:getPlayerById(id)
    if not (from and ai:isEnemy(from)) then return { "Cancel" }, 0 end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = e and e.data.card
    if card and not card.is_damage_card and card.type ~= Card.TypeTrick and
      table.contains(choices, "tj238__xianyin_discard") then
      return { "tj238__xianyin_discard" }, 1
    end
    return { "tj238__xianyin_draw" }, 1
  end,
})

return xianyin
