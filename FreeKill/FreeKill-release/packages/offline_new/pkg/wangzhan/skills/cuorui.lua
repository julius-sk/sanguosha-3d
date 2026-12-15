
local cuorui = fk.CreateSkill {
  name = "wzzz__cuorui",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["wzzz__cuorui"] = "挫锐",
  [":wzzz__cuorui"] = "限定技，准备阶段，你可以将手牌摸至X张并跳过本回合判定阶段（X为场上手牌数最多角色的手牌数，至多摸五张牌）。",

  ["#wzzz__cuorui-invoke"] = "挫锐：你可以摸%arg张牌并跳过本回合判定阶段",

  ["$wzzz__cuorui1"] = "区区乌合之众，如何困得住我？！",
  ["$wzzz__cuorui2"] = "今日就让你见识见识老牛的厉害！",
}

cuorui:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player)
    return player == target and player:hasSkill(cuorui.name) and player.phase == Player.Start and
      player:usedSkillTimes(cuorui.name, Player.HistoryGame) == 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
  end,
  on_cost = function(self, event, target, player)
    local room = player.room
    local num = player:getHandcardNum()
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      if p:getHandcardNum() > num then
        num = p:getHandcardNum()
      end
    end
    num = math.min(num - player:getHandcardNum(), 5)
    if room:askToSkillInvoke(player, {
      skill_name = cuorui.name,
      prompt = "#wzzz__cuorui-invoke:::" .. num,
    }) then
      event:setCostData(self, { num = num })
      return true
    end
  end,
  on_use = function(self, event, target, player)
    player:drawCards(event:getCostData(self).num, cuorui.name)
    player:skip(Player.Judge)
  end,
})

return cuorui
