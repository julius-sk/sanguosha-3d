
local yuanding = fk.CreateSkill {
  name = "wzzz__yuanding",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__yuanding"] = "缘定",
  [":wzzz__yuanding"] = "锁定技，亮将后，你选择其中一项：1.〖良助〗添加限定技标签；2.失去〖结姻〗。",

  ["wzzz__yuanding_liangzhu"] = "“良助”添加限定技标签",
  ["wzzz__yuanding_jieyin"] = "失去“结姻”",
}

yuanding:addEffect(fk.GamePrepared, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yuanding.name) and
      (player:hasSkill("wzzz__liangzhu", true) or player:hasSkill("ex__jieyin", true))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if player:hasSkill("wzzz__liangzhu", true) then
      table.insert(choices, "wzzz__yuanding_liangzhu")
    end
    if player:hasSkill("jieyin", true) then
      table.insert(choices, "wzzz__yuanding_jieyin")
    end
    local choice = room:askToChoice(player, {
      skill_name = yuanding.name,
      choices = choices,
    })
    if choice == "wzzz__yuanding_liangzhu" then
      room:setPlayerMark(player, yuanding.name, "wzzz__liangzhu")
    else
      room:handleAddLoseSkills(player, "-ex__jieyin")
    end
  end,
})

return yuanding
