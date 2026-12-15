local moqi = fk.CreateSkill{
  name = "mhsj__moqi",
}

Fk:loadTranslationTable {
  ["mhsj__moqi"] = "魔契",
  [":mhsj__moqi"] = "每次变身限一次，出牌阶段，你可以消耗至少3点魔力并失去所有体力，然后你的〖恒辉〗所有数值翻倍，"..
  "你保持变身状态直到结束阶段。",

  ["#mhsj__moqi"] = "魔契：消耗至少3点魔力并失去所有体力，令〖恒辉〗所有数值翻倍",
}

local U = require "packages.offline_new.ofl_util"

moqi:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#mhsj__moqi",
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    return UI.Spin {
      from = 3,
      to = player:getMark("@!mhsj_energy"),
    }
  end,
  can_use = function(self, player)
    return player:getMark("@!mhsj_energy") > 2 and player:getMark(moqi.name) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:addPlayerMark(player, moqi.name, 1)
    room:setPlayerMark(player, "mhsj__moqi_using", 1)
    room:addPlayerMark(player, "prevent_quit_henshin", 1)
    U.costEnergy(player, self.interaction.data, "mhsj")
    if player.dead then return end
    if player.hp > 0 then
      room:loseHp(player, player.hp, moqi.name, player)
      if player.dead then return end
    end
    room:addPlayerMark(player, "mhsj__henghui_update", 1)
  end,
})

moqi:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player.phase == Player.Finish and
      player:getMark("mhsj__moqi_using") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "mhsj__moqi_using", 0)
    room:removePlayerMark(player, "prevent_quit_henshin", 1)
    U.quitHenshin(player, "mhsj")
  end,
})

moqi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, moqi.name, 0)
end)

return moqi