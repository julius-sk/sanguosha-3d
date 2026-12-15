
local zhuhu = fk.CreateSkill {
  name = "ofl__weisi_zhuhu&",
}

Fk:loadTranslationTable{
  ["ofl__weisi_zhuhu&"] = "朱户",
  [":ofl__weisi_zhuhu&"] = "摸牌阶段，你将手牌数摸至场上最多。",
}

zhuhu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player.phase == Player.Draw and
      table.contains(player:getTableMark("@[ofl__weisi]"), zhuhu.name) and
      table.find(player.room.alive_players, function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local n = player:getHandcardNum()
    for _, p in ipairs(player.room.alive_players) do
      if p:getHandcardNum() > n then
        n = p:getHandcardNum()
      end
    end
    player:drawCards(n - player:getHandcardNum(), zhuhu.name)
  end,
})

return zhuhu
