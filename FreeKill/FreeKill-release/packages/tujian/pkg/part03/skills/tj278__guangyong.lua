-- General: tj278__weidongzhuo (威董卓)  Skill: 犷勇
-- adapted from tenyear/pkg/tenyear_wei/skills/guangyong.lua (FreeKill community package, GPL-3.0)

local tj278__guangyong = fk.CreateSkill {
  name = "tj278__guangyong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj278__guangyong"] = "犷勇",
  [":tj278__guangyong"] = "锁定技，你使用牌指定自己为目标后，加一点体力上限；你使用牌指定其他角色为目标后，减一点体力上限并获得其中一个目标一张牌。",

  ["#tj278__guangyong-choose"] = "犷勇：选择一名目标角色，获得其一张牌",

}

tj278__guangyong:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj278__guangyong.name) and data.firstTarget then
      if table.contains(data.use.tos, player) then
        return true
      end
      if table.find(data.use.tos, function (p)
        return p ~= player and not p.dead
      end) then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if table.contains(data.use.tos, player) then
      -- 牌面：只加1点体力上限（官方还摸一张牌、且至多加到8）
      room:changeMaxHp(player, 1)
      if player.dead then return end
    end

    if table.find(data.use.tos, function (p)
      return p ~= player and not p.dead
    end) then
      -- 牌面：先减1点体力上限（不要求已受伤），再获得其中一个目标一张牌
      room:changeMaxHp(player, -1)
      if player.dead then return end
      local targets = table.filter(data.use.tos, function (p)
        return p ~= player and not p.dead and not p:isNude()
      end)
      if #targets == 0 then return end
      if #targets > 1 then
        targets = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = tj278__guangyong.name,
          prompt = "#tj278__guangyong-choose",
          cancelable = false,
        })
      end
      local to = targets[1]
      local card = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = tj278__guangyong.name,
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, tj278__guangyong.name)
    end
  end,
})

-- 锁定技内部选择：从牌最多的敌人那里拿牌
tj278__guangyong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (best == nil or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    return { best or ai:getEnabledTargets()[1] }, 1
  end,
})

return tj278__guangyong
