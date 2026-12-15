
local kuanghan = fk.CreateSkill {
  name = "kuanghan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["kuanghan"] = "匡汉",
  [":kuanghan"] = "限定技，出牌阶段，你可以令所有蜀势力角色或同族武将摸两张牌。",

  ["#kuanghan"] = "匡汉：令所有蜀势力角色或同族武将摸两张牌！",
}

local U = require "packages.utility.utility"

local families = {
  "liubei", "liushan", "liufeng", "liuyong", "liulis", "liuchen", "liuxuan",
  "guanyu", "guanxings", "guanping", "guannings", "guansuo", "guanyinping", "guanyueg",
  "zhangfei", "zhangbaos", "xingcai", "zhangjinyun",
  "guanxingzhangbao",
}

kuanghan:addEffect("active", {
  anim_type = "support",
  prompt = "#kuanghan",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(kuanghan.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    local room = player.room
    local tos = table.filter(room.alive_players, function (p)
      return p.kingdom == "shu" or U.FamilyMember(player, p)
    end)
    if player.general == "liubeiguanyuzhangfei" or player.deputyGeneral == "liubeiguanyuzhangfei" then
      for _, p in ipairs(room.alive_players) do
        if not table.contains(tos, p) then
          local name = Fk.generals[p.general].trueName
          if name:startsWith("god") then
            name = string.sub(name, 4)
          end
          if table.contains(families, name) then
            table.insert(tos, p)
          end
          if p.deputyGeneral ~= "" then
            name = Fk.generals[p.deputyGeneral].trueName
            if name:startsWith("god") then
              name = string.sub(name, 4)
            end
            if table.contains(families, name) then
              table.insert(tos, p)
            end
          end
        end
      end
    end
    room:sortByAction(tos)
    return { tos = tos }
  end,
  on_use = function(self, room, effect)
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        p:drawCards(2, kuanghan.name)
      end
    end
  end,
})

return kuanghan
