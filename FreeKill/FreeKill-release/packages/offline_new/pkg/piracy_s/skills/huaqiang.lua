local huaqiang = fk.CreateSkill{
  name = "ofl__huaqiang",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["ofl__huaqiang"] = "花枪",
  [":ofl__huaqiang"] = "转换技，阳：当你使用【杀】指定一名角色为目标后，你可以移去一枚“云”标记，令其锁定技失效，直至其回合结束；"..
  "阴：你可以移去一枚“云”标记，将【桃】当【酒】、【酒】当【桃】使用或打出。",

  ["#ofl__huaqiang_yang-invoke"] = "花枪：你可以移去一枚“云”标记，令 %dest 锁定技失效直至其回合结束",
  ["#ofl__huaqiang_yin-invoke"] = "花枪：你可以移去一枚“云”标记，将【桃】当【酒】、【酒】当【桃】使用或打出",
  ["@@ofl__huaqiang"] = "锁定技失效",
}

huaqiang:addEffect("viewas", {
  pattern = "peach,analeptic",
  prompt = "#ofl__huaqiang_yin-invoke",
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local vs_pattern = {
      max_num = 1,
      min_num = 1,
      pattern = "peach,analeptic",
    }
    if card_name == "peach" then
      vs_pattern.pattern = "analeptic"
    elseif card_name == "analeptic" then
      vs_pattern.pattern = "peach"
    end
    return vs_pattern
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local _c = Fk:getCardById(cards[1])
    local c
    if _c.name == "peach" then
      c = Fk:cloneCard("analeptic")
    elseif _c.name == "analeptic" then
      c = Fk:cloneCard("peach")
    else
      return nil
    end
    c.skillName = huaqiang.name
    c:addSubcard(cards[1])
    return c
  end,
  before_use = function (self, player, use)
    player.room:removePlayerMark(player, "@ofl__shichen", 1)
  end,
  enabled_at_play = function (self, player)
    return player:getMark("@ofl__shichen") > 0 and player:getSwitchSkillState(huaqiang.name) == fk.SwitchYin
  end,
  enabled_at_response = function (self, player, response)
    return player:getMark("@ofl__shichen") > 0 and player:getSwitchSkillState(huaqiang.name) == fk.SwitchYin
  end,
})

huaqiang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huaqiang.name) and
      data.card.trueName == "slash" and
      player:getMark("@ofl__shichen") > 0 and player:getSwitchSkillState(huaqiang.name) == fk.SwitchYang
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = huaqiang.name,
      prompt = "#ofl__huaqiang_yang-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl__shichen", 1)
    room:setPlayerMark(data.to, "@@ofl__huaqiang", 1)
  end,
})

huaqiang:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl__huaqiang", 0)
  end,
})

huaqiang:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return
      from:getMark("@@ofl__huaqiang") > 0 and
      skill:hasTag(Skill.Compulsory, false) and
      skill:isPlayerSkill(from)
  end,
})

return huaqiang
