local songwei = fk.CreateSkill{
  name = "ofl_mou__songwei",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_mou__songwei"] = "颂威",
  [":ofl_mou__songwei"] = "主公技，锁定技，出牌阶段开始时，你获得X枚“颂”标记（X为本局游戏其他魏势力角色数的两倍）。",

  ["$ofl_mou__songwei1"] = "朕之玉言，可决万民生死！",
  ["$ofl_mou__songwei2"] = "受禅汉庭，德大可参日月！",
}

songwei:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player)
    return target == player and player:hasSkill(songwei.name) and player.phase == Player.Play and
      player:getMark("@ofl_mou__xingshang_song") < 9 and
      table.find(player.room.players, function(p)
        return p.kingdom == "wei" and p ~= player
      end)
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    local num = #table.filter(room.players, function(p)
      return p.kingdom == "wei" and p ~= player
    end)
    room:addPlayerMark(player, "@ofl_mou__xingshang_song", math.min(num * 2, 9 - player:getMark("@ofl_mou__xingshang_song")))
  end,
})

return songwei
