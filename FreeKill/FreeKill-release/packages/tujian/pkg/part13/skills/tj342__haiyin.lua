-- General: 族荀采 (tj342__zuxuncai) / Skill: 还阴 (tj342__haiyin)
-- original（时机同 ol/pkg/menfa/skills/huanyin.lua）。读法（见 status.json notes）：
-- * 从尚存的选项里随机取两项，按序号顺序执行；①执行后从选项里删除（之后只剩②③，两项都执行）。
-- * ①“倒置”：〖烈誓〗的循环方向和〖点盏〗的执行顺序反过来（标记 @@tj342__haiyin_reversed）。
-- * ②“复原一名角色的所有区域”：你选一名角色（可以是自己），恢复其被废除的装备栏和判定区；然后你回复体力至2。
local haiyin = fk.CreateSkill{
  name = "tj342__haiyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj342__haiyin"] = "还阴",
  [":tj342__haiyin"] = "锁定技，当你进入濒死状态时，你随机执行以下两项：①倒置“烈誓”和“点盏”的所有选项并删除此项；②复原一名角色的所有区域并回复你的体力至2; ③摸四张牌。",

  ["@@tj342__haiyin_reversed"] = "烈誓点盏已倒置",
  ["#tj342__haiyin-resume"] = "还阴：选择一名角色，复原其所有区域",
  ["#tj342__haiyin_log"] = "%from 的〖还阴〗随机执行了：%arg",
  ["tj342__haiyin1"] = "①倒置",
  ["tj342__haiyin2"] = "②复原区域并回复至2",
  ["tj342__haiyin3"] = "③摸四张牌",
}

haiyin:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(haiyin.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pool = { 2, 3 }
    if player:getMark("tj342__haiyin_deleted") == 0 then table.insert(pool, 1, 1) end
    local picked = table.random(pool, 2)
    table.sort(picked)
    room:sendLog{
      type = "#tj342__haiyin_log", from = player.id,
      arg = table.concat(table.map(picked, function(i) return Fk:translate("tj342__haiyin" .. i) end), "、"),
    }
    for _, i in ipairs(picked) do
      if player.dead then return end
      if i == 1 then
        room:setPlayerMark(player, "@@tj342__haiyin_reversed", 1 - math.min(1, player:getMark("@@tj342__haiyin_reversed")))
        room:setPlayerMark(player, "tj342__haiyin_deleted", 1)
      elseif i == 2 then
        local candidates = table.filter(room.alive_players, function(p) return #p.sealedSlots > 0 end)
        if #candidates > 0 then
          local to = candidates[1]
          if #candidates > 1 then
            to = room:askToChoosePlayers(player, {
              targets = candidates, min_num = 1, max_num = 1,
              skill_name = haiyin.name, prompt = "#tj342__haiyin-resume", cancelable = false,
            })[1] or candidates[1]
          end
          room:resumePlayerArea(to, table.simpleClone(to.sealedSlots))
        end
        if not player.dead and player.hp < 2 then
          room:recover{ who = player, num = 2 - player.hp, recoverBy = player, skillName = haiyin.name }
        end
      else
        player:drawCards(4, haiyin.name)
      end
    end
  end,
})

-- AI（锁定技内部选择）：复原区域优先自己，其次友方
haiyin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:getEnabledTargets()
    if table.contains(tos, ai.player) then return { ai.player }, 1 end
    local f = table.find(tos, function(p) return ai:isFriend(p) end)
    return { f or tos[1] }, 1
  end,
})

return haiyin
