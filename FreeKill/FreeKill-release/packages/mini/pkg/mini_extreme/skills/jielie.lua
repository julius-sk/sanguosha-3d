local jielie = fk.CreateSkill {
  name = "mini__jielie",
}

Fk:loadTranslationTable{
  ["mini__jielie"] = "节烈",
  [":mini__jielie"] = "出牌阶段限一次，你可以选择一项，令一名其他角色：1.其可以使用一张手牌，若此牌为红色【杀】，" ..
  "则你失去1点体力，然后你可以再次发动〖节烈〗；2.你下次发动〖相知〗时，令其获得相同效果。",

  ["#mini__jielie"] = "节烈：令一名其他角色执行一项",
  ["mini__jielie1"] = "使用一张手牌",
  ["mini__jielie2"] = "其下次获得“相知”效果",
  ["#mini__jielie-use"] = "节烈：你可以使用一张牌，若为红色【杀】，%src 失去1点体力且可再次发动“节烈”",

  ["$mini__jielie1"] = "此生逢伯符，足以慰平生。",
  ["$mini__jielie2"] = "所幸遇郎君，流离得良人。",
}

local miniUtil = require "packages.mini.mini_util"

jielie:addEffect("active", {
  anim_type = "support",
  card_num = 0,
  target_num = 1,
  prompt = "#mini__jielie",
  interaction = function()
    return UI.ComboBox { choices = { "mini__jielie1", "mini__jielie2" } }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(jielie.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = jielie.name
    local player = effect.from
    local target = effect.tos[1]
    if self.interaction.data == "mini__jielie1" then
      local use = room:askToUseRealCard(target, {
        skill_name = skillName,
        prompt = "#mini__jielie-use:" .. player.id,
        pattern = "^(jink,nullification)|.|.|hand",
      })
      if use then
        room:useCard(use)
        if player:isAlive() and use.card.trueName == "slash" and use.card.color == Card.Red then
          room:loseHp(player, 1, skillName)
          if player:isAlive() then
            player:setSkillUseHistory(skillName, 0, Player.HistoryPhase)
          end
        end
      end
    else
      local mark = target:getMark("@@mini__xiangzhi")
      if mark == 0 then mark = {} end
      table.insertIfNeed(mark, player.id)
      room:setPlayerMark(target, "@@mini__xiangzhi", mark)
    end
    if player:isAlive() and player:hasSkill("mini__xiangzhi", true) then
      miniUtil.changeRhyme(player, "mini__xiangzhi")
    end
  end,
})

return jielie
