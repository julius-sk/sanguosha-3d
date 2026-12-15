-- SPDX-License-Identifier: GPL-3.0-or-later

local impasse_desc = [=====[
  # 绝境之战

  当年太阳神三国杀中推出的一主七反boss模式。
  此为新月杀移植，对照着太阳神源代码修补了不少描述，并对部分规则进行了修改。

  ___

  ## 流程说明

  游戏开始时，由主公选择武将。之后，其他玩家选择武将，场上的身份配置是1主7反。

  主公没有主公技。

  游戏开始之前，还进行以下准备工作：

  - 主公装备【白银狮子】。
  - 主公随机获得技能组之一：【思略】【克敌】，或【济世】【大吉】。
  - 若主公武将牌上体力上限不超过3，则体力上限为7, 否则体力上限为8，然后将体力值设为体力上限。
  - 然后所有角色各获得一个随机的技能。

  ___

  ## Boss暴走

  当主公体力值降低到3或更低后，进入暴走状态。Boss技能中的暴走指的就是此处的暴走状态。

  - 主公获得X枚“暴走”标记（X为存活反贼数）。
  - 主公体力上限变为3。
  - 主公获得技能【孤战】【激战】【独断】。
  - 主公弃置判定区内所有牌并重置武将牌。
  - 立刻终止本轮游戏。

  暴走状态下，主公的回合开始时，失去一枚暴走标记。
  当反贼阵亡后，若暴走标记数量大于存活反贼数，主公也失去一枚暴走。

  当主公失去最后一枚暴走标记后，触发 **[绝境之战]** 事件：

  所有反贼依次判定，若不为【桃】或【酒】，其失去所有体力。

  主公的结束阶段，若其处于暴走状态但没有暴走标记，则直接阵亡。

  为了加快游戏进程，增加以下几点：

  - 第2、3、4轮，每轮开始时，如果主公未暴走，所有反贼失去1点体力。
  - 第5轮及以后，每轮开始时，必定触发 **[绝境之战]** 事件。

  ___

  ## Boss技能一览

  - **思略**：锁定技，摸牌阶段，你改为摸等同于体力值张牌。暴走：改为获得其他角色各一张牌。
  - **克敌**：你受到伤害后，可摸X张牌（X为你的体力值）。暴走：X为存活角色数。
  - **济世**：准备阶段，若你的手牌数不大于X（X为你的体力值，暴走：X为存活角色数与你的体力上限之和），你可以获得其他角色各一张手牌，若其无手牌则失去1点体力（暴走：失去2点体力）。
  - **大吉**：锁定技，结束阶段，你摸X张牌（X为你的体力值）；当你受到大于1点的伤害时，令此伤害-1。暴走：X为存活角色数，且当你成为普通锦囊牌的唯一目标时，若你已受伤，此牌无效。
  - **孤战**：锁定技，若你未装备武器，你使用【杀】无次数限制。
  - **激战**：锁定技，你造成伤害后，回复1点体力；当你的手牌数小于X时，你将手牌补至X（X为存活角色数）。
  - **独断**：锁定技，你不能成为延时锦囊牌的目标。

  ___

  ## 奖惩规则

  - 主公杀死反贼摸两张牌。
  - 反贼杀死反贼，弃掉所有手牌。
  - 反贼死亡后，主公减一点体力上限（至少为3）

  ___

  ## 游戏结束条件

  - 主公死亡：反贼获胜。
  - 反贼全部死亡：主公获胜。
]=====]

local impasse_getLogic = function()
  local impasse_logic = GameLogic:subclass("impasse_logic")

  function impasse_logic:assignRoles()
    local room = self.room
    local n = #room.players
    local roles = {
      "lord", "rebel", "rebel", "rebel", "rebel", "rebel", "rebel", "rebel",
    }

    for i = 1, n do
      local p = room.players[i]
      p.role = roles[i]
      room:setPlayerProperty(p, "role_shown", true)
      room:broadcastProperty(p, "role")
    end
  end

  function impasse_logic:attachSkillToPlayer(player, skillName)
    local skill = Fk.skills[skillName]
    if skill and skill:hasTag(Skill.Lord) then return end
    return GameLogic.attachSkillToPlayer(self, player, skillName)
  end

  return impasse_logic
end

local impasse_mode = fk.CreateGameMode{
  name = "impasse_fight",
  minPlayer = 8,
  maxPlayer = 8,
  logic = impasse_getLogic,
  rule = "#impasse_rule&",
  reward_punish = function(self, victim, killer)
    local room = victim.room
    if killer then
      if killer.role == "lord" then
        killer:drawCards(2, "game_rule")
      else
        killer:throwAllCards("h", "game_rule")
      end
    end

    local lord = room:getLord() ---@cast lord -nil
    if lord.maxHp > 3 then
      room:changeMaxHp(lord, -1)
    end

    if lord:getMark("@impasse_frantic") > #room.alive_players - 1 then
      room:removePlayerMark(lord, "@impasse_frantic", 1)
    end
  end,
}

Fk:loadTranslationTable{
  ["impasse_fight"] = "绝境之战",
  [":impasse_fight"] = impasse_desc,
}

return impasse_mode

