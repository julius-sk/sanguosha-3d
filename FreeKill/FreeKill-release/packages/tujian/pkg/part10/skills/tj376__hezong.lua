-- General: 鲁肃 (tj376__lusu) / Skill: 合纵 (tj376__hezong)
-- original
-- 取舍：「距离1以内的角色」包含你自己；该角色就是你时只摸一张、弃牌的也是你。
-- 「从牌堆顶或牌堆底」由你选一次，两人都从同一处摸。「随机一名角色弃置一张牌」= 随机选出的那人自己选一张弃置。
local hezong = fk.CreateSkill {
  name = "tj376__hezong",
}

Fk:loadTranslationTable{
  ["tj376__hezong"] = "合纵",
  [":tj376__hezong"] = "当一名与你距离1以内的角色成为伤害牌的唯一目标后，你可以与其从牌堆顶或牌堆底各摸一张牌，然后你与其随机一名角色弃置一张牌。",

  ["#tj376__hezong-invoke"] = "合纵：你可以与 %dest 各摸一张牌，然后你与其随机一人弃置一张牌",
  ["tj376__hezong_top"] = "从牌堆顶摸牌",
  ["tj376__hezong_bottom"] = "从牌堆底摸牌",
  ["#tj376__hezong-discard"] = "合纵：请弃置一张牌",
}

hezong:addEffect(fk.TargetConfirmed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(hezong.name) and not target.dead and data.card.is_damage_card and
      data:isOnlyTarget(target) and (target == player or player:distanceTo(target) <= 1)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = hezong.name,
      prompt = "#tj376__hezong-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tj376__hezong_top", "tj376__hezong_bottom" },
      skill_name = hezong.name,
    })
    local place = choice == "tj376__hezong_bottom" and "bottom" or "top"
    player:drawCards(1, hezong.name, place)
    if target ~= player and not target.dead then
      target:drawCards(1, hezong.name, place)
    end
    local list = table.filter({ player, target ~= player and target or nil }, function(p)
      return not p.dead
    end)
    if #list == 0 then return end
    local who = table.random(list)
    if who:isNude() then return end
    room:askToDiscard(who, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = hezong.name,
      cancelable = false,
      prompt = "#tj376__hezong-discard",
    })
  end,
})

-- AI：目标是自己或友方时发动（双方各摸一张、随机一人弃一张，对我方净赚）；目标是敌人不发动。
hezong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or 0)
    return to ~= nil and ai:isFriend(to)
  end,
})

return hezong
