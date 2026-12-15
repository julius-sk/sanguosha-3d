-- General: 星袁术 (tj291__xingyuanshu) / Skill: 圮秩 (tj291__pizhi)
-- adapted from tenyear/pkg/tenyear_star/skills/pizhi.lua (FreeKill community package, GPL-3.0)
local tj291__pizhi = fk.CreateSkill {
  name = "tj291__pizhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj291__pizhi"] = "圮秩",
  [":tj291__pizhi"] = "锁定技，摸牌阶段，你多摸X张牌（X为你的“玺角”数）。弃牌阶段开始时，你弃置X张手牌，不足则改为失去一点体力。当一名角色死亡时，若其势力与生效“玺角”的势力相同，你失去该“玺角”，然后摸Y张牌（Y为你共失去的“玺角”数）。",

}

local function xijiao(player)
  return #player:getTableMark("@tj291__canxi_exist_kingdoms")
end

-- 摸牌阶段多摸 X 张（X 为“玺角”数）
tj291__pizhi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj291__pizhi.name) and xijiao(player) > 0
  end,
  on_use = function (self, event, target, player, data)
    data.n = data.n + xijiao(player)
  end,
})

-- 弃牌阶段开始时弃置 X 张手牌，不足则改为失去 1 点体力
tj291__pizhi:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj291__pizhi.name) and player.phase == Player.Discard and xijiao(player) > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local x = xijiao(player)
    local can = table.filter(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    if #can >= x then
      room:askToDiscard(player, {
        min_num = x, max_num = x, include_equip = false,
        skill_name = tj291__pizhi.name, cancelable = false,
      })
    else
      room:loseHp(player, 1, tj291__pizhi.name)
    end
  end,
})

tj291__pizhi:addEffect(fk.Death, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj291__pizhi.name) then
      if player:getMark("@canxi1-round") == target.kingdom or player:getMark("@canxi2-round") == target.kingdom then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@canxi1-round") == target.kingdom then
      room:setPlayerMark(player, "@canxi1-round", 0)
    end
    if player:getMark("@canxi2-round") == target.kingdom then
      room:setPlayerMark(player, "@canxi2-round", 0)
    end
    if room:removeTableMark(player, "@tj291__canxi_exist_kingdoms", target.kingdom) then
      room:addPlayerMark(player, "tj291__canxi_removed_kingdoms")
    end
    player:drawCards(player:getMark("tj291__canxi_removed_kingdoms"), tj291__pizhi.name)
  end,
})

return tj291__pizhi
