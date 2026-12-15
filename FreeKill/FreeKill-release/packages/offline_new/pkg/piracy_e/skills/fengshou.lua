local fengshou = fk.CreateSkill {
  name = "mhsj__fengshou",
}

Fk:loadTranslationTable{
  ["mhsj__fengshou"] = "风守",
  [":mhsj__fengshou"] = "当你变身后，你可以重新分配与你距离为1的角色的座次，然后消耗任意点魔力，令等量角色受到的火焰伤害+1。",

  ["$mhsj__fengshou"] = "风守",
  ["#mhsj__fengshou-choose"] = "风守：消耗至多%arg点魔力，令等量角色受到的火焰伤害+1",
  ["@mhsj__fengshou"] = "风守",
}

local U = require "packages.offline_new.ofl_util"

fengshou:addEffect(U.AfterHenshin, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengshou.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local disabledPlayerIds = table.map(table.filter(room.alive_players, function(p)
      return p:compareDistance(player, 1, ">") or p:compareDistance(player, 1, "<")
    end), Util.IdMapper)
    if #room.alive_players - #disabledPlayerIds > 1 then
      local availablePlayerIds = table.map(room.alive_players, Util.IdMapper)
      local result = room:askToCustomDialog(player, {
        skill_name = fengshou.name,
        component = {
          url = "packages/mobile/qml/TaMoBox.qml",
          prop = {
            allPlayerIds = availablePlayerIds,
            disabledPlayerIds = disabledPlayerIds,
            titleName = "$mhsj__fengshou",
          },
        }
      })
      local players = {}
      for seat, playerId in pairs(result) do
        players[seat] = room:getPlayerById(playerId)
      end
      room:arrangeSeats(players)
      room:arrangeTurn()
    end
    local targets = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = player:getMark("@!mhsj_energy"),
      prompt = "#mhsj__fengshou-choose:::"..player:getMark("@!mhsj_energy"),
      skill_name = fengshou.name,
      cancelable = true,
    })
    if #targets > 0 then
      for _, p in ipairs(targets) do
        room:addPlayerMark(p, "@mhsj__fengshou", 1)
      end
      U.costEnergy(player, #targets, "mhsj")
    end
  end,
})

fengshou:addEffect(fk.DamageInflicted, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@mhsj__fengshou") > 0 and
      data.damageType == fk.FireDamage
  end,
  on_refresh = function (self, event, target, player, data)
    data:changeDamage(player:getMark("@mhsj__fengshou"))
  end,
})

return fengshou
