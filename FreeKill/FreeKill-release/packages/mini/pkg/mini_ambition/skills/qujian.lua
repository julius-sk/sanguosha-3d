local qujian = fk.CreateSkill {
  name = "qujian",
}

Fk:loadTranslationTable{
  ["qujian"] = "祛僭",
  [":qujian"] = "出牌阶段限一次，你可以视为使用一张【杀】。然后若此【杀】造成过伤害，你可删除你的“危鸾”描述中的一项可分配效果，" ..
  "并令其中剩余效果和场上已分配的效果的数值+1。",

  ["#qujian-viewAs"] = "祛僭：你可视为使用一张【杀】，若造成过伤害，你可删除“危鸾”的一项且剩余项和场上已分配效果数值+1",
  ["#qujian-remove"] = "祛僭：你可删除“危鸾”中的一项，令剩余项和场上已分配效果数值+1",

  ["$qujian1"] = "父亲若能一试，或可救此危局。",
  ["$qujian2"] = "此间有尽忠之语，切不可对外人所道。",
}

qujian:addEffect("viewas", {
  prompt = "#qujian-viewAs",
  pattern = "slash",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 0 then
      return
    end

    local slash = Fk:cloneCard("slash")
    slash.skillName = qujian.name
    return slash
  end,
  after_use = function(self, player, use)
    if use.damageDealt and player:isAlive() and #player:getTableMark("weiluanf_removed-noclear") < 4 then
      local choices = table.filter(
        { "weiluanf_draw", "weiluanf_hand", "weiluanf_slash", "weiluanf_range" },
        function(effect)
          return not table.contains(player:getTableMark("weiluanf_removed-noclear"), effect)
        end
      )
      table.insert(choices, "Cancel")

      local room = player.room
      local choice = room:askToChoice(
        player,
        {
          choices = choices,
          skill_name = qujian.name,
          prompt = "#qujian-remove",
        }
      )

      if choice ~= "Cancel" then
        if player:hasSkill("weiluanf", true, true) then
          room:addTableMarkIfNeed(player, "weiluanf_removed-noclear", choice)
        end
        for _, p in ipairs(room.players) do
          for _, effect in ipairs({ "weiluanf_draw", "weiluanf_hand", "weiluanf_slash", "weiluanf_range" }) do
            if p:getMark("@" .. effect .. "-round-noclear") > 0 then
              room:addPlayerMark(p, "@" .. effect .. "-round-noclear")
            end
          end
        end
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(qujian.name, Player.HistoryPhase) == 0
  end,
  enabled_at_response = Util.FalseFunc,
})

return qujian
