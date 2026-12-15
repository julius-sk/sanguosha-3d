local jinghong = fk.CreateSkill {
  name = "mhsj__jinghong",
}

Fk:loadTranslationTable{
  ["mhsj__jinghong"] = "惊鸿",
  [":mhsj__jinghong"] = "闪耀战姬不因此技能获得牌后，你可以消耗1点魔力并令其判定，若为黑色，其获得之并重复此流程；"..
  "你使用黑色牌无次数限制，你的黑色牌不计入手牌上限。",

  ["#mhsj__jinghong-invoke"] = "惊鸿：是否消耗1点魔力，令 %dest 重复判定并获得黑色判定牌？",
}

local U = require "packages.offline_new.ofl_util"

jinghong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(jinghong.name) and player:getMark("@!mhsj_energy") > 0 then
      for _, move in ipairs(data) do
        if move.to and move.toArea == Player.Hand and
          (move.to.general:startsWith("mhsj2__") or move.to.deputyGeneral:startsWith("mhsj2__")) and
          move.skillName ~= jinghong.name and not move.to.dead then
          return true
        end
      end
    end
  end,
  on_trigger = function (self, event, target, player, data)
    local targets = {}
    for _, move in ipairs(data) do
      if move.to and move.toArea == Player.Hand and
        move.skillName ~= jinghong.name then
        table.insert(targets, move.to)
      end
    end
    for _, p in ipairs(targets) do
      if not player:hasSkill(jinghong.name) or player:getMark("@!mhsj_energy") == 0 then return end
      if (p.general:startsWith("mhsj2__") or p.deputyGeneral:startsWith("mhsj2__")) and
        not p.dead then
        event:setCostData(self, { tos = {p} })
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    return player.room:askToSkillInvoke(player, {
      skill_name = jinghong.name,
      prompt = "#mhsj__jinghong-invoke::"..to.id,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    U.costEnergy(player, 1, "mhsj")
    local to = event:getCostData(self).tos[1]
    if to.dead then return end
    while true do
      local judge = {
        who = to,
        reason = jinghong.name,
        pattern = ".|.|black",
      }
      room:judge(judge)
      if not judge:matchPattern() or to.dead then
        break
      end
    end
  end,
})

jinghong:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.reason == jinghong.name and data.card.color == Card.Black and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, nil, jinghong.name)
  end,
})

jinghong:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    if player:hasSkill(jinghong.name) and card then
      return card:matchVSPattern(".|.|black")
    end
  end,
})

jinghong:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    if player:hasSkill(jinghong.name) then
      return card.color == Card.Black
    end
  end,
})

return jinghong
