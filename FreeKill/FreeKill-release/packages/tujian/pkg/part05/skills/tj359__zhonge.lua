-- 伍孚 (tj359__wufu) / 忠锷 (tj359__zhonge)
-- adapted from tenyear/pkg/tenyear_yj/skills/zhonge.lua (FreeKill community package, GPL-3.0)

local tj359__zhonge = fk.CreateSkill {
  name = "tj359__zhonge",
}

Fk:loadTranslationTable{
  ["tj359__zhonge"] = "忠锷",
  [":tj359__zhonge"] = "出牌阶段限一次，你可以将手牌调整至体力上限，然后与一名其他角色同时选择一项并依次执行：1.你与其各摸一张牌；2.你与其各视为对对方使用一张【杀】。若你与其选择的选项不同，你执行每项操作时多执行一次。",

  ["#tj359__zhonge"] = "忠锷：将手牌调整至体力上限",
  ["#tj359__zhonge-target"] = "忠锷：选择一名其他角色，与其同时选择一项并依次执行",
  ["#tj359__zhonge-choice"] = "忠锷：选择一项执行",
  ["tj359__zhonge_draw"] = "与其各摸一张牌",
  ["tj359__zhonge_slash"] = "与其依次视为对对方使用【杀】",

}

tj359__zhonge:addEffect("active", {
  anim_type = "control",
  prompt = "#tj359__zhonge",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj359__zhonge.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local skillName = tj359__zhonge.name
    local player = effect.from
    local x = player:getHandcardNum() - player.maxHp
    if x < 0 then
      player:drawCards(-x, skillName)
    else
      room:askToDiscard(player, {
        min_num = x,
        max_num = x,
        include_equip = false,
        skill_name = skillName,
        cancelable = false,
      })
    end
    if player.dead then return end
    local targets = room:getOtherPlayers(player)
    if#targets == 0 then return end
    local target = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj359__zhonge-target",
      skill_name = skillName,
      cancelable = false,
    })[1]

    local result = room:askToJointChoice(player, {
      players = { player, target },
      choices = { "tj359__zhonge_draw", "tj359__zhonge_slash" },
      skill_name = skillName,
      prompt = "#tj359__zhonge-choice:" .. player.id,
      send_log = false,
    })

    if result[player] == result[target] then
      if result[player] == "tj359__zhonge_draw" then
        for _ = 1, 2, 1 do
          if not player.dead then
            player:drawCards(1, skillName)
          end
          if not target.dead then
            target:drawCards(1, skillName)
          end
        end
      else
        for _ = 1, 4, 1 do
          if player.dead or target.dead then break end
          local slash = Fk:cloneCard("slash")
          slash.skillName = skillName
          if player:canUseTo(slash, target, { bypass_distances = true, bypass_times = true }) then
            room:useCard{
              from = player,
              tos = { target },
              card = slash,
              extraUse = true,
            }
          end
          local tmp = player
          player = target
          target = tmp
        end
      end
    else
      if not player.dead then
        player:drawCards(1, skillName)
        if not player.dead then
          player:drawCards(1, skillName)
        end
      end
      if not target.dead then
        target:drawCards(1, skillName)
      end
      for i = 1, 3, 1 do
        if player.dead or target.dead then break end
        if i == 3 then
          local tmp = player
          player = target
          target = tmp
        end
        local slash = Fk:cloneCard("slash")
        slash.skillName = skillName
        if player:canUseTo(slash, target, { bypass_distances = true, bypass_times = true }) then
          room:useCard{
            from = player,
            tos = { target },
            card = slash,
            extraUse = true,
          }
        end
      end
    end
  end,
})

-- AI: use late in the phase when it does not cost more than 1 discard; pair with a friend (both pick draw).
-- Joint choice: friends -> draw; vs an enemy it is a guessing game -> random.
local zhongePartner = {} -- wufu id -> chosen partner id (server-side memory for the joint choice)

tj359__zhonge:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 0.5,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    if player:getHandcardNum() > player.maxHp + 1 then return end
    return { {}, {} }, 60 + 30 * (player.maxHp - player:getHandcardNum())
  end,
})

tj359__zhonge:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then
      for _, p in ipairs(ai:getEnabledTargets()) do
        if not best or p.hp < best.hp then best = p end
      end
    end
    if best then zhongePartner[ai.player.id] = best.id end
    return best and { best } or {}, 1
  end,
})

tj359__zhonge:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local prompt = ai.data[6] or ""
    local wufu = ai.room:getPlayerById(tonumber(prompt:split(":")[2]))
    local other = wufu
    if wufu == ai.player then other = ai.room:getPlayerById(zhongePartner[ai.player.id]) end
    if other and ai:isFriend(other) then return { "tj359__zhonge_draw" }, 1 end
    return { table.random(ai.data[1]) }, 1
  end,
})

return tj359__zhonge
