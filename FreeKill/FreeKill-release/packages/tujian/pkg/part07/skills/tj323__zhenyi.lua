-- General: 张琪瑛 (tj323__zhangqiying) / Skill: 真仪 (tj323__zhenyi)
-- adapted from tenyear/pkg/tenyear_sp/skills/zhenyi.lua (FreeKill community package, GPL-3.0)
local tj323__zhenyi = fk.CreateSkill {
  name = "tj323__zhenyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj323__zhenyi"] = "真仪",
  [":tj323__zhenyi"] = "锁定技，当“法箓”移除三个同花色后，你本局游戏使用此花色的牌无距离限制且不能被响应。当“法箓”移除三个各不相同的花色后，你本局游戏“点化”可观看的牌数+1（最多+4）。",

  ["@tj323__zhenyi"] = "真仪",

}

tj323__zhenyi:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@tj323__zhenyi"), data.card:getSuitString(true))
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(table.simpleClone(player.room.players))
  end,
})

tj323__zhenyi:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    local mark = player:getTableMark("@tj323__zhenyi")
    if #mark > 0 then
      return card and card:matchVSPattern(".|.|" ..
        table.concat(table.map(mark, function(suit) return string.sub(suit, 5) end), ","))
    end
  end,
})

tj323__zhenyi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj323__zhenyi", 0)
end)

return tj323__zhenyi
