
local xianzhou = fk.CreateSkill {
  name = "mini_ex__xianzhou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["mini_ex__xianzhou"] = "献州",
  [":mini_ex__xianzhou"] = "限定技，出牌阶段，你可以将装备区里的所有牌交给一名其他角色，然后你回复X点体力，"..
  "该角色对其攻击范围内的至多X名角色各造成1点伤害（X为你以此法交给该角色的牌的数量）。",

  ["#mini_ex__xianzhou"] = "献州：将所有装备交给一名角色，你回复等量体力，其对攻击范围内等量角色造成伤害",
  ["#mini_ex__xianzhou-choose"] = "献州：对攻击范围内至多%arg名角色各造成1点伤害",

  ["$mini_ex__xianzhou1"] = "丞相奉命讨贼，吾等安敢不识时务。",
  ["$mini_ex__xianzhou2"] = "妾闻有德者居之，此州自当为丞相所有。",
}

xianzhou:addEffect("active", {
  anim_type = "control",
  prompt = "#mini_ex__xianzhou",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xianzhou.name, Player.HistoryGame) == 0 and #player:getCardIds("e") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = #player:getCardIds("e")
    room:obtainCard(target, player:getCardIds("e"), false, fk.ReasonGive, player)
    if not player.dead then
      room:recover{
        who = player,
        num = n,
        recoverBy = player,
        skillName = xianzhou.name,
      }
    end
    if target.dead then return end
    local targets = table.filter(room:getOtherPlayers(target, false), function(p)
      return target:inMyAttackRange(p)
    end)
    if #targets > 0 then
      local tos = room:askToChoosePlayers(target, {
        targets = targets,
        min_num = 1,
        max_num = n,
        prompt = "#mini_ex__xianzhou-choose:::"..n,
        skill_name = xianzhou.name,
        cancelable = true,
      })
      if #tos > 0 then
        room:sortByAction(tos)
        for _, p in ipairs(tos) do
          if not p.dead then
            room:damage{
              from = target,
              to = p,
              damage = 1,
              skillName = xianzhou.name,
            }
          end
        end
      end
    end
  end,
})

return xianzhou
