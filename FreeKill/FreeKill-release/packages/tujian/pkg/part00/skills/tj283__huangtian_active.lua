-- General: 界张角 (tj283__jiezhangjiao)
-- Skill: 黄天 (attached skill "tj283__huangtian_active&" handed to non-Qun characters (user ruling 2026-12-11) by tj283__huangtian)
-- adapted from ol/pkg/ol_ex/skills/huangtian_active.lua (GPL-3.0)
local huangtian_active = fk.CreateSkill {
  name = "tj283__huangtian_active&",
}

Fk:loadTranslationTable{
  ["tj283__huangtian_active&"] = "黄天",
  [":tj283__huangtian_active&"] = "出牌阶段限一次，你可以将一张【闪】、【闪电】或黑桃手牌交给张角。",

  ["#tj283__huangtian"] = "黄天：选择一张【闪】、【闪电】或♠手牌交给一名拥有“黄天”的角色",
}

huangtian_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj283__huangtian",
  mute = true,
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    if player:usedSkillTimes(huangtian_active.name, Player.HistoryPhase) < 1 and player.kingdom ~= "qun" then
      return table.find(Fk:currentRoom().alive_players, function(p) return p:hasSkill("tj283__huangtian") and p ~= player end)
    end
    return false
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 1 and (Fk:getCardById(to_select).trueName == "jink" or Fk:getCardById(to_select).trueName == "lightning" or
      Fk:getCardById(to_select).suit == Card.Spade) and
      table.contains(player:getCardIds("h"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room.alive_players, function(p)
      return p:hasSkill("tj283__huangtian") and p ~= player
    end)
    local target
    if #targets == 1 then
      target = targets[1]
    else
      target = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = "tj283__huangtian",
        prompt = "#tj283__huangtian",
        cancelable = false,
      })[1]
    end
    if not target then return end
    room:notifySkillInvoked(target, "tj283__huangtian")
    target:broadcastSkillInvoke("tj283__huangtian")
    room:doIndicate(player, { target })
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, "tj283__huangtian", nil, true, player)
  end,
})

return huangtian_active
