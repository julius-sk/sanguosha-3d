-- General: 谋陈群 (tj032__mouchenqun) / Skill: 创律
-- original
-- 判断（待用户确认）：
--   * 游戏开始时由你从自己开始按座次依次给每名角色选一个还没分出去的品阶（8 人局剩一个不用）；
--   * 「对数字小的品阶角色使用牌时」：使用者有品阶，且此牌的目标中有品阶数字比使用者小的角色；每张牌只交一次；
--     使用者是你自己时不交；交的是使用者手牌和装备区里随机一张；
--   * 「造成或受到伤害后品阶数-1」：每次伤害事件各-1，不低于 1；没有品阶的角色（如后登场的替补）不受影响。
local P = require "packages.tujian.pkg.part12.pinjie_util"

local chuanglv = fk.CreateSkill {
  name = "tj032__chuanglv",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj032__chuanglv"] = "创律",
  [":tj032__chuanglv"] = "锁定技，游戏开始时，你给所有角色分配一个品阶（1-9，无重复品阶，最高为1，最低为9），每名角色对数字小的品阶角色使用牌时随机交给你一张牌，每名角色造成或受到伤害后品阶数-1。",

  ["#tj032__chuanglv-assign"] = "创律：为 %dest 选择品阶（1 最高，9 最低）",
}

chuanglv:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chuanglv.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local left = {}
    for i = 1, 9 do
      local used = table.find(room.alive_players, function(p) return P.get(p) == i end)
      if not used then table.insert(left, tostring(i)) end
    end
    local order = { player }
    table.insertTable(order, room:getOtherPlayers(player, false))
    for _, p in ipairs(order) do
      if #left == 0 then break end
      if not P.has(p) then
        local choice = room:askToChoice(player, {
          choices = table.simpleClone(left),
          skill_name = chuanglv.name,
          prompt = "#tj032__chuanglv-assign::" .. p.id,
        })
        table.removeOne(left, choice)
        room:setPlayerMark(p, P.MARK, tonumber(choice))
      end
    end
  end,
})

chuanglv:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chuanglv.name) and target ~= player and not target.dead and P.has(target) and
      not target:isNude() and
      table.find(data.tos or {}, function(p) return P.has(p) and P.get(p) < P.get(target) end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local id = table.random(target:getCardIds("he"))
    player.room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonGive, chuanglv.name, nil, false, target)
  end,
})

local lowerSpec = {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(chuanglv.name) and P.has(target) and not target.dead
  end,
  on_refresh = function(self, event, target, player, data)
    P.change(target, -1)
  end,
}
-- 场上有多个创律时只降一次：只让存活的第一个创律拥有者处理
local function firstOwner(room)
  for _, p in ipairs(room.alive_players) do
    if p:hasSkill(chuanglv.name) then return p end
  end
end
chuanglv:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target and lowerSpec.can_refresh(self, event, target, player, data) and firstOwner(player.room) == player
  end,
  on_refresh = lowerSpec.on_refresh,
})
chuanglv:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target and lowerSpec.can_refresh(self, event, target, player, data) and firstOwner(player.room) == player
  end,
  on_refresh = lowerSpec.on_refresh,
})

-- AI（锁定技内部选择）：友方（含自己）给数字小的品阶，敌人给数字大的——敌人对品阶小的友方用牌时要交牌
chuanglv:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = table.simpleClone(ai.data[1])
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]) or -1)
    table.sort(choices, function(a, b) return tonumber(a) < tonumber(b) end)
    if to and ai:isEnemy(to) then return { choices[#choices] }, 1 end
    return { choices[1] }, 1
  end,
})

return chuanglv
