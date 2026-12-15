-- General: 卧龙&凤雏 (tj169__wolongfengchu)
-- Skill: 鸾凤 (tj169__luanfeng)
-- adapted from ol/pkg/qifu/skills/luanfeng.lua

local luanfeng = fk.CreateSkill{
  name = "tj169__luanfeng",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj169__luanfeng"] = "鸾凤",
  [":tj169__luanfeng"] = "限定技，当一名体力上限大于等于你的角色进入濒死状态时，你可以令其回复体力至3点并摸牌至六张，恢复你与其所有装备栏，删除“游龙”的“每回合各限一次”并重置“游龙”使用过的牌名。",

  ["#tj169__luanfeng-invoke"] = "鸾凤：是否令 %dest 回复体力至3点、摸牌至六张并恢复你与其被废除的装备栏？",
}

luanfeng:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luanfeng.name) and target.maxHp >= player.maxHp and
      player:usedSkillTimes(luanfeng.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = luanfeng.name,
      prompt = "#tj169__luanfeng-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target.hp < 3 then
      room:recover {
        who = target,
        num = math.min(3, target.maxHp) - target.hp,
        recoverBy = player,
        skillName = luanfeng.name,
      }
    end
    if not target.dead then
      local n = target:getHandcardNum()
      if n < 6 then
        target:drawCards(6 - n, luanfeng.name)
      end
    end
    local tos = { player }
    table.insertIfNeed(tos, target)
    for _, p in ipairs(tos) do
      if not p.dead then
        local slots = table.filter(p.sealedSlots, function (slot)
          return slot ~= Player.JudgeSlot and slot ~= Player.HandSlot
        end)
        if #slots > 0 then
          room:resumePlayerArea(p, slots)
        end
      end
    end
    if player.dead then return end
    room:setPlayerMark(player, "tj169__youlong_unlimited", 1)
    room:setPlayerMark(player, "@$tj169__youlong", 0)
  end,
})

-- AI：只救队友（含自己）
luanfeng:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local id = tonumber(ai.data[2]:split(":")[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to ~= nil and ai:isFriend(to)
  end,
})

return luanfeng
