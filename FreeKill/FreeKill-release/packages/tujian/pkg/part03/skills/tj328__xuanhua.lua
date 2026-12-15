-- General: tj328__nanhualaoxian (南华老仙)  Skill: 宣化
-- adapted from jsrg/pkg/beginning/skills/xuanhua.lua (FreeKill community package, GPL-3.0)

local tj328__xuanhua = fk.CreateSkill {
  name = "tj328__xuanhua",
}

Fk:loadTranslationTable{
  ["tj328__xuanhua"] = "宣化",
  [":tj328__xuanhua"] = "准备阶段，你可以进行【闪电】判定，然后若你未因此而受到伤害，你可以令一名角色回复1点体力；结束阶段，你可以进行结果反转执行的【闪电】判定，然后若你未因此而受到伤害，你可以对一名角色造成1点雷电伤害。",

  ["#tj328__xuanhua1-invoke"] = "宣化：你可以进行【闪电】判定，若未受到伤害，你可以令一名角色回复1点体力",
  ["#tj328__xuanhua2-invoke"] = "宣化：你可以进行反转的【闪电】判定，若未受到伤害，你可以对一名角色造成1点雷电伤害",

  ["#tj328__xuanhua1-choose"] = "宣化：你可以令一名角色回复1点体力",
  ["#tj328__xuanhua2-choose"] = "宣化：你可以对一名角色造成1点雷电伤害",
}

tj328__xuanhua:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj328__xuanhua.name) and
      (player.phase == Player.Start or player.phase == Player.Finish)
  end,
  on_cost = function(self, event, target, player, data)
    local prompt = "#tj328__xuanhua1-invoke"
    if player.phase == Player.Finish then
      prompt = "#tj328__xuanhua2-invoke"
    end
    return player.room:askToSkillInvoke(player, {
      skill_name = tj328__xuanhua.name,
      prompt = prompt,
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = JudgeData:new {
      who = player,
      reason = "lightning",
      pattern = ".|2~9|spade",
    }
    if player.phase == Player.Finish then
      judge:reversePattern()
    end
    room:judge(judge)
    if judge:matchPattern() then
      room:damage{
        to = player,
        damage = 3,
        damageType = fk.ThunderDamage,
        skillName = "lightning_skill",
        extra_data = {
          tj328__xuanhua = player,
        }
      }
    end
    if not player.dead and player:getMark("tj328__xuanhua-phase") == 0 then
      local targets = table.filter(room.alive_players, function(p)
        return p:isWounded()
      end)
      local prompt = "#tj328__xuanhua1-choose"
      if player.phase == Player.Finish then
        targets = room.alive_players
        prompt = "#tj328__xuanhua2-choose"
      end
      if #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = tj328__xuanhua.name,
        prompt = prompt,
      })
      if #to > 0 then
        to = to[1]
        if player.phase == Player.Start then
          room:recover{
            who = to,
            num = 1,
            recoverBy = player,
            skillName = tj328__xuanhua.name,
          }
        else
          room:damage{
            from = player,
            to = to,
            damage = 1,
            damageType = fk.ThunderDamage,
            skillName = tj328__xuanhua.name,
          }
        end
      end
    end
  end,
})

tj328__xuanhua:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.extra_data and data.extra_data.tj328__xuanhua == player and not player.dead
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj328__xuanhua-phase", 1)
  end,
})

-- 准备阶段：正常闪电判定（约 15% 受 3 点雷伤），体力 >= 4，或有尊道且体力 >= 3 才判；
-- 结束阶段：反转判定（约 85% 受伤），只有手里有尊道可用的♠2~9 牌（体力 >= 4）时才判。
tj328__xuanhua:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local hp = player.hp + player.shield
    local zundao = player:hasSkill("tj328__zundao")
    -- 装备着太平要术（经合可给自己）时雷伤会被防止，两次都放心判
    if table.find(player:getCardIds("e"), function(id) return Fk:getCardById(id).name == "js__peace_spell" end) then
      return true
    end
    if (ai.data[2] or ""):startsWith("#tj328__xuanhua2") then
      return zundao and hp >= 4 and table.find(player:getCardIds("he"), function(id)
        local c = Fk:getCardById(id)
        return c.suit == Card.Spade and c.number >= 2 and c.number <= 9
      end) ~= nil
    end
    return hp >= 4 or (zundao and hp >= 3)
  end,
})
-- 回复：体力最低的受伤友方；伤害：体力最低的敌人
tj328__xuanhua:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local heal = (ai.data[2] or ""):startsWith("#tj328__xuanhua1")
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if (heal and ai:isFriend(p) and p:isWounded()) or (not heal and ai:isEnemy(p)) then
        if best == nil or p.hp < best.hp then best = p end
      end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

return tj328__xuanhua
