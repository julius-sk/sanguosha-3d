
local dimeng = fk.CreateSkill{
  name = "ofl_shi__dimeng",
}

Fk:loadTranslationTable {
  ["ofl_shi__dimeng"] = "缔盟",
  [":ofl_shi__dimeng"] = "出牌阶段限一次，你可以令两名手牌数之差不大于3的角色交换手牌，" ..
  "然后你可以与交换后手牌数多的角色各摸一张牌。",

  ["#ofl_shi__dimeng"] = "缔盟：令两名手牌数之差不大于3的角色交换手牌",
  ["#ofl_shi__dimeng-draw"] = "缔盟：是否与 %dest 各摸一张牌？",

  ["$ofl_shi__dimeng1"] = "两家联盟若成，则无虑强曹之患。",
  ["$ofl_shi__dimeng2"] = "今为将军陈以时势，望明缔盟之重也。",
}

dimeng:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_shi__dimeng",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(dimeng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      local x1 = to_select:getHandcardNum()
      local x2 = selected[1]:getHandcardNum()
      return (x1 > 0 or x2 > 0) and math.abs(x1 - x2) <= 3
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target1 = effect.tos[1]
    local target2 = effect.tos[2]
    room:swapAllCards(player, { target1, target2 }, dimeng.name)
    if player.dead then return end
    local who
    if target1:getHandcardNum() > target2:getHandcardNum() then
      who = target1
    elseif target1:getHandcardNum() < target2:getHandcardNum() then
      who = target2
    end
    if who and
      room:askToSkillInvoke(player, {
        skill_name = dimeng.name,
        prompt = "#ofl_shi__dimeng-draw::"..who.id,
      }) then
      player:drawCards(1, dimeng.name)
      if not who.dead then
        who:drawCards(1, dimeng.name)
      end
    end
  end,
})

return dimeng
