-- General: tj002__weicaocao (威曹操)  Skill: 掇月
-- adapted from tenyear/pkg/tenyear_wei/skills/duoyue.lua (FreeKill community package, GPL-3.0)

local tj002__duoyue = fk.CreateSkill{
  name = "tj002__duoyue",
}

Fk:loadTranslationTable{
  ["tj002__duoyue"] = "掇月",
  [":tj002__duoyue"] = "出牌阶段开始时，你可以依次进行至多三次拼点，你可令赢的角色摸当前拼点次数张牌。若你赢，你可改为对一名角色造成1点伤害并终止后续拼点。",

  ["#tj002__duoyue-choose"] = "掇月：与一名角色拼点，你可令赢的角色摸%arg张牌，若你赢可以改为造成伤害",
  ["#tj002__duoyue-damage"] = "掇月：你可放弃摸%arg张牌改为对一名角色造成1点伤害，终止后续拼点",
  ["#tj002__duoyue-draw"] = "掇月：你可令 %dest 摸%arg张牌",

}

tj002__duoyue:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj002__duoyue.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return player:canPindian(p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = tj002__duoyue.name,
      prompt = "#tj002__duoyue-choose:::1",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]

    for n = 1, 3 do
      local pindian = player:pindian({to}, tj002__duoyue.name)
      local winner = pindian.results[to].winner
      if winner and not winner.dead then
        if winner == player then
          local victim = room:askToChoosePlayers(player, {
            min_num = 1,
            max_num = 1,
            targets = room.alive_players,
            skill_name = tj002__duoyue.name,
            prompt = "#tj002__duoyue-damage:::" .. n,
            cancelable = true,
          })
          if #victim > 0 then
            victim = victim[1]
            room:damage{
              from = player,
              to = victim,
              damage = 1,
              skillName = tj002__duoyue.name,
            }
            return
          end
        end

        if
          player:isAlive() and
          room:askToSkillInvoke(
            player,
            { skill_name = tj002__duoyue.name, prompt = "#tj002__duoyue-draw::" .. winner.id .. ":" .. n }
          )
        then
          winner:drawCards(n, tj002__duoyue.name)
        end
      end
      if n == 3 or player.dead then
        return
      end

      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return player:canPindian(p)
      end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = tj002__duoyue.name,
        prompt = "#tj002__duoyue-choose:::".. (n + 1),
      })

      if #tos == 0 then
        break
      end

      to = tos[1]
    end
  end,
})

-- 拼点对象：手牌最少的敌人（第一次只在手里有点数 >= 10 的牌时发起）；赢了对体力最低的敌人造成伤害；
-- 赢家是友方才让其摸牌
tj002__duoyue:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt = ai.data[2] or ""
    local targets = ai:getEnabledTargets()
    local best
    if prompt:startsWith("#tj002__duoyue-damage") then
      for _, p in ipairs(targets) do
        if ai:isEnemy(p) and (best == nil or p.hp + p.shield < best.hp + best.shield) then best = p end
      end
      if not best then return {}, 0 end
      return { best }, 1
    end
    if prompt == "#tj002__duoyue-choose:::1" and not table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).number >= 10
    end) then
      return {}, 0
    end
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})
tj002__duoyue:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    return to ~= nil and ai:isFriend(to)
  end,
})

return tj002__duoyue
