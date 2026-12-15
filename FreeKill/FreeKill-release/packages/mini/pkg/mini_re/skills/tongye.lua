local tongye = fk.CreateSkill({
  name = "mini_mou__tongye",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__tongye"] = "统业",
  [":mini_mou__tongye"] = "锁定技，结束阶段，你猜测直到你的下个准备阶段，场上的装备牌数是否发生变化（你的猜测内容其他角色不可见）。若猜对，" ..
  "你获得一枚“业”（至多拥有2个“业”标记）。",

  ["mini_mou__tongye1"] = "统业猜测:有变化",
  ["mini_mou__tongye2"] = "统业猜测:无变化",
  ["@mini_mou__tongye"] = "业",
  ["@[private]mini_mou__tongye_record"] = "统业",
  ["mini_mou__tongye_change"] = "有变",
  ["mini_mou__tongye_unchange"] = "不变",

  ["$mini_mou__tongye1"] = "天下已然三分，然吾终归一统！",
  ["$mini_mou__tongye2"] = "天下大势，分久必合，而吴乃一统之基！",
}

local U = require "packages.utility.utility"

tongye:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tongye.name) then
      if player.phase == Player.Finish then
        return true
      elseif player.phase == Player.Start then
        return #U.getPrivateMark(player, "mini_mou__tongye_record") > 0
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, p in ipairs(room.alive_players) do
      n = n + #p:getCardIds("e")
    end
    if player.phase == Player.Start then
      local guess = U.getPrivateMark(player, "mini_mou__tongye_record")[1]
      if guess == "mini_mou__tongye_change" then
        if player:getMark("mini_mou__tongye_num") ~= n and player:getMark("@mini_mou__tongye") < 2 then
          room:addPlayerMark(player, "@mini_mou__tongye", 1)
        end
        room:setPlayerMark(player, "@@mini_mou__tongye1", 0)
      else
        if player:getMark("mini_mou__tongye_num") == n and player:getMark("@mini_mou__tongye") < 2 then
          room:addPlayerMark(player, "@mini_mou__tongye", 1)
        end
        room:setPlayerMark(player, "@@mini_mou__tongye2", 0)
      end
      room:setPlayerMark(player, "@[private]mini_mou__tongye_record", 0)
    else
      room:setPlayerMark(player, "mini_mou__tongye_num", n)
      local choice = room:askToChoice(player, {
        choices = { "mini_mou__tongye1", "mini_mou__tongye2" },
        skill_name = tongye.name,
      })
      local guess = choice == "mini_mou__tongye1" and
        "mini_mou__tongye_change" or
        "mini_mou__tongye_unchange"
      U.setPrivateMark(player, "mini_mou__tongye_record", { guess })
    end
  end,
})

return tongye
