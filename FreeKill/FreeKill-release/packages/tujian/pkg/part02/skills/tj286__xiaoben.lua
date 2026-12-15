-- General: 威马腾 (tj286__weimateng) / Skill: 骁贲 (tj286__xiaoben)
-- adapted from tenyear/pkg/tenyear_wei/skills/xiaoben.lua (FreeKill community package, GPL-3.0)

local tj286__xiaoben = fk.CreateSkill {
  name = "tj286__xiaoben",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj286__xiaoben"] = "骁贲",
  [":tj286__xiaoben"] = "连招技（伤害牌+非基本牌），你可以移动一个“骑”并可以移去所有其他角色的“骑”，其他角色每失去1个“骑”便受到1点伤害。",

  ["@@tj286__xiaoben"] = "骁贲 +非基本牌",
  ["#tj286__xiaoben-invoke"] = "骁贲：是否移动一个“骑”，然后可以移除“骑”造成伤害",
  ["#tj286__xiaoben-damage"] = "骁贲：是否移除所有其他角色的“骑”并造成伤害？",

}

tj286__xiaoben:addAuxActiveSkill("#tj286__xiaoben_active", {
  card_num = 0,
  target_num = 2,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return to_select:getMark("@tj286__heqi") > 0
    else
      return #selected == 1
    end
  end,
})

tj286__xiaoben:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return
      data.from == player and
      data.card.type ~= Card.TypeBasic and
      player:hasSkill(tj286__xiaoben.name) and
      (data.extra_data or {}).combo_skill and
      data.extra_data.combo_skill[tj286__xiaoben.name] and
      #player.room.alive_players > 1 and
      not table.every(
        player.room.alive_players,
        function(p)
          return p:getMark("@tj286__heqi") == 0
        end
      )
  end,
  on_cost = function(self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = "#tj286__xiaoben_active",
      prompt = "#tj286__xiaoben-invoke",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj286__xiaoben.name
    local room = player.room
    room:setPlayerMark(player, "@@tj286__xiaoben", 0)
    local tos = event:getCostData(self).tos or {}
    room:removePlayerMark(tos[1], "@tj286__heqi", 1)
    room:addPlayerMark(tos[2], "@tj286__heqi", 1)
    tos = table.filter(room:getAlivePlayers(), function(p)
      return p ~= player and p:getMark("@tj286__heqi") > 0
    end)
    if #tos > 0 and room:askToSkillInvoke(player, {
      skill_name = skillName,
      prompt = "#tj286__xiaoben-damage",
    }) then
      for _, p in ipairs(tos) do
        if p:isAlive() then
          local x = p:getMark("@tj286__heqi")
          if x > 0 then
            room:setPlayerMark(p, "@tj286__heqi", 0)
            room:damage{
              from = player,
              to = p,
              damage = x,
              skillName = tj286__xiaoben.name,
            }
          end
        end
      end
    end
  end,
})

tj286__xiaoben:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj286__xiaoben.name, true)
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj286__xiaoben") > 0 and data.card.type ~= Card.TypeBasic then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[tj286__xiaoben.name] = true
    end
    if data.card.is_damage_card then
      room:setPlayerMark(player, "@@tj286__xiaoben", 1)
    else
      room:setPlayerMark(player, "@@tj286__xiaoben", 0)
    end
  end,
})

tj286__xiaoben:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@@tj286__xiaoben", 0)
end)

-- AI: 把自己/队友的“骑”移给体力最低的敌人（没有就在敌人之间挪）；
-- 之后若其他角色身上敌人的“骑”多于队友的（队友按 1.5 倍算）就移去全部“骑”造成伤害
local function xiaobenScore(ai)
  local score = 0
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    local n = p:getMark("@tj286__heqi")
    if ai:isEnemy(p) then score = score + n elseif ai:isFriend(p) then score = score - 1.5 * n end
  end
  return score
end
tj286__xiaoben:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.data[1] ~= "#tj286__xiaoben_active" then return nil end
    local player = ai.player
    local others = ai.room:getOtherPlayers(player, false)
    local enemies = table.filter(others, function(p) return ai:isEnemy(p) end)
    table.sort(enemies, function(a, b) return a.hp < b.hp end)
    if #enemies == 0 then return nil end
    local src = table.find(others, function(p) return ai:isFriend(p) and p:getMark("@tj286__heqi") > 0 end)
    if not src and player:getMark("@tj286__heqi") > 0 then src = player end
    if src then return { {}, { src, enemies[1] } }, 1 end
    -- 只有敌人有“骑”：挪到体力最低的敌人身上（数量不变）
    src = table.find(enemies, function(p) return p ~= enemies[1] and p:getMark("@tj286__heqi") > 0 end)
    if src then return { {}, { src, enemies[1] } }, 1 end
    if enemies[1]:getMark("@tj286__heqi") > 0 and #enemies > 1 then
      return { {}, { enemies[1], enemies[2] } }, 1
    end
    return nil
  end,
})
tj286__xiaoben:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    return xiaobenScore(ai) > 0
  end,
})

return tj286__xiaoben
