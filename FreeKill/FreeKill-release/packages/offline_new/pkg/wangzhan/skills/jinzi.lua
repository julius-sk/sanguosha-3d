
local jinzi = fk.CreateSkill {
  name = "wzzz__jinzi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__jinzi"] = "锦姿",
  [":wzzz__jinzi"] = "锁定技，若你的装备区里没有防具牌，你视为装备着【白银狮子】。"..
  "每轮限一次，你可以将一张武器牌或防具牌当【杀】使用，然后你可以令此【杀】无次数限制并失去〖锦姿〗。",

  ["#wzzz__jinzi"] = "锦姿：你可以将一张武器或防具牌当【杀】使用",
  ["#wzzz__jinzi-invoke"] = "锦姿：是否失去此技能，令此【杀】不计次数？",
}

jinzi:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#wzzz__jinzi",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|.|.|weapon,armor",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("slash")
    c.skillName = jinzi.name
    c:addSubcard(cards[1])
    return c
  end,
  before_use = function (self, player, use)
    if player.room:askToSkillInvoke(player, {
      skill_name = jinzi.name,
      prompt = "#wzzz__jinzi-invoke",
    }) then
      use.extraUse = true
      player.room:handleAddLoseSkills(player, "-wzzz__jinzi")
    end
  end,
  enabled_at_play = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryRound) == 0
  end,
  enabled_at_response = function (self, player, response)
    return not response and player:usedEffectTimes(self.name, Player.HistoryRound) == 0
  end,
})

jinzi:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jinzi.name) and
      data.damage > 1 and not player:isFakeSkill(self) and
      not player:getEquipment(Card.SubtypeArmor) and
      Fk.skills["#silver_lion_skill"] ~= nil and Fk.skills["#silver_lion_skill"]:isEffectable(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:broadcastPlaySound("./packages/maneuvering/audio/card/silver_lion")
    room:setEmotion(player, "./packages/maneuvering/image/anim/silver_lion")
    data:changeDamage(1 - data.damage)
  end,
})

return jinzi
