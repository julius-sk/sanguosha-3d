
local gongxin = fk.CreateSkill {
  name = "ofl2__gongxin",
  max_phase_use_time = function (self, player)
    return player:getMark("ofl2__gongxin-turn") > 0 and player:getMark("ofl2__gongxin-turn") or 1
  end,
}

Fk:loadTranslationTable{
  ["ofl2__gongxin"] = "攻心",
  [":ofl2__gongxin"] = "出牌阶段限一次，你可以观看一名其他角色的手牌，然后展示其中一张，"..
  "若此牌为<font color='red'>♥</font>，你弃置此牌或将此牌置于牌堆顶。",

  ["#ofl2__gongxin"] = "攻心：观看一名角色的手牌并展示其中一张牌",
}

gongxin:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl2__gongxin",
  target_num = 1,
  card_num = 0,
  times = function(self, player)
    if player.phase == Player.Play then
      if player:getMark("ofl2__gongxin-turn") > 0 then
        return player:getMark("ofl2__gongxin-turn") - player:usedSkillTimes(gongxin.name, Player.HistoryPhase)
      else
        return 1 - player:usedSkillTimes(gongxin.name, Player.HistoryPhase)
      end
    end
    return -1
  end,
  can_use = function (self, player)
    return player:usedSkillTimes(gongxin.name, Player.HistoryPhase) <
      (player:getMark("ofl2__gongxin-turn") > 0 and player:getMark("ofl2__gongxin-turn") or 1)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = room:askToChooseCard(player, {
      target = target,
      flag = { card_data = { { target:toLogString(), target:getCardIds("h") } } },
      skill_name = gongxin.name,
    })
    local yes = Fk:getCardById(id).suit == Card.Heart
    target:showCards(id)
    if yes and table.contains(target:getCardIds("h"), id) then
      local choice = room:askToChoice(player, {
        skill_name = gongxin.name,
        choices = { "gongxin_discard", "gongxin_put" },
      })
      if choice == "gongxin_discard" then
        room:throwCard(id, gongxin.name, target, player)
      elseif choice == "gongxin_put" then
        room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, gongxin.name, nil, true)
      end
    end
  end,
})

return gongxin
