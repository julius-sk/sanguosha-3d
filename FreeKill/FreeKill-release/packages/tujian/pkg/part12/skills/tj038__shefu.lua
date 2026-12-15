-- General: 程昱 (tj038__chengyu) / Skill: 设伏
-- adapted from tenyear/pkg/tenyear_huicui/skills/shefu.lua (FreeKill community package, GPL-3.0)
-- 改动：「伏兵」只记牌名，不扣置牌；受到伤害按点数各触发一次；无效后当前回合角色随机一个技能失效；
--       使用者是当前回合角色时，你可以视为使用该伏兵牌。
-- 判断（待用户确认）：
--   * 记录可以重复的牌名；按牌的真名比（火【杀】也算【杀】）；对所有其他角色使用的牌生效（不限手牌）；
--   * 「此牌无效」对所有目标无效（同界诸葛亮·破谋的裁定）；
--   * 「随机一个技能失效」持续到本回合结束，只从武将技能里随机（不含装备技能）；
--   * 视为使用的伏兵牌由你重新选择目标，无距离限制、不可响应；当前不能使用（如【闪】【无懈可击】）则不能视为使用。
local U = require "packages.utility.utility"

local shefu = fk.CreateSkill {
  name = "tj038__shefu",
}

Fk:loadTranslationTable{
  ["tj038__shefu"] = "设伏",
  [":tj038__shefu"] = "结束阶段或当你受到一点伤害后，你可以记录一个非装备牌的名称，称为“伏兵”。当其他角色于你回合外使用牌时，你可以移去一张记录名称相同的“伏兵”，然后此牌无效且当前回合角色随机一个技能失效。若此时是使用者的回合，你可以视为使用该伏兵牌（无距离限制且无法响应）。",

  ["#tj038__shefu-record"] = "设伏：你可以记录一个非装备牌的牌名作为“伏兵”",
  ["@tj038__shefu"] = "伏兵",
  ["#tj038__shefu-invoke"] = "设伏：是否移去“伏兵”【%arg】，令 %dest 使用的%arg2无效？",
  ["#tj038__shefu-use"] = "设伏：你可以视为使用【%arg】（无距离限制且不可响应）",
  ["#tj038__shefu-invalid"] = "%from 的技能 %arg 本回合失效",
}

local function record(player)
  local room = player.room
  local names = Fk:getAllCardNames("btd", true)
  local choice = U.askForChooseCardNames(room, player, names, 1, 1, shefu.name, "#tj038__shefu-record", names, true)
  if choice and #choice > 0 then
    room:addTableMark(player, "@tj038__shefu", choice[1])
    return true
  end
end

shefu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shefu.name) and player.phase == Player.Finish
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    record(player)
  end,
})

shefu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shefu.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    record(player)
  end,
})

shefu:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shefu.name) and target ~= player and player.room.current ~= player and
      table.contains(player:getTableMark("@tj038__shefu"), data.card.trueName)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
        skill_name = shefu.name,
        prompt = "#tj038__shefu-invoke::" .. target.id .. ":" .. data.card.trueName .. ":" .. data.card:toLogString(),
      }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local name = data.card.trueName
    room:removeTableMark(player, "@tj038__shefu", name)
    data:setNullified()
    data.nullified = true
    local cur = room.current
    if cur and not cur.dead then
      local skills = table.filter(cur:getSkillNameList(), function(s)
        local sk = Fk.skills[s]
        return sk and cur:hasSkill(s) and sk:isPlayerSkill(cur)
      end)
      if #skills > 0 then
        local s = table.random(skills)
        room:invalidateSkill(cur, s, "-turn", shefu.name)
        room:sendLog{ type = "#tj038__shefu-invalid", from = cur.id, arg = s, toast = true }
      end
    end
    if cur == target and not player.dead then
      room:askToUseVirtualCard(player, {
        name = name,
        skill_name = shefu.name,
        prompt = "#tj038__shefu-use:::" .. name,
        cancelable = true,
        extra_data = { bypass_distances = true, bypass_times = true, extraUse = true, tj038__shefu_dis = true },
      })
    end
  end,
})

-- 视为使用的伏兵牌不可响应
shefu:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.skillName == shefu.name
  end,
  on_refresh = function(self, event, target, player, data)
    data.disresponsiveList = table.simpleClone(player.room.players)
  end,
})

-- AI：只对敌人使用的牌发动伏兵；之后视为使用的伏兵牌收益为正才用。
-- 注意：记录伏兵用的是自定义对话框（askForChooseCardNames），电脑没有可挂的策略，可取消时等于不记录。
local U12 = require "packages.tujian.pkg.part12.p12_util"
shefu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    return to ~= nil and ai:isEnemy(to)
  end,
})
shefu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    return U12.aiVirtualThink(self, ai, 0)
  end,
})

return shefu
