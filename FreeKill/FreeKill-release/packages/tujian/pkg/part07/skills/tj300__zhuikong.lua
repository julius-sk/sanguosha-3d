-- General: 伏皇后 (tj300__fuhuanghou) / Skill: 惴恐
-- adapted from yj/pkg/yj2013/skills/zhuikong.lua
local zhuikong = fk.CreateSkill {
  name = "tj300__zhuikong",
}

Fk:loadTranslationTable{
  ["tj300__zhuikong"] = "惴恐",
  [":tj300__zhuikong"] = "其他角色的准备阶段，你可以与其拼点：若你赢，本回合该角色只能对自己使用牌；若你没赢，本回合其与你的距离视为1。",
  ["#tj300__zhuikong-invoke"] = "惴恐：你可以与 %dest 拼点，若赢则其本回合只能对自己使用牌",
  ["@@tj300__zhuikong-turn"] = "惴恐",
}

zhuikong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhuikong.name) and target ~= player and target.phase == Player.Start and
      not target.dead and player:canPindian(target)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = zhuikong.name,
      prompt = "#tj300__zhuikong-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local pindian = player:pindian({ target }, zhuikong.name)
    if target.dead then return end
    if pindian.results[target].winner == player then
      room:setPlayerMark(target, "@@tj300__zhuikong-turn", 1)
    elseif not player.dead then
      room:addTableMark(target, "tj300__zhuikong_dist-turn", player.id)
    end
  end,
})

zhuikong:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and from:getMark("@@tj300__zhuikong-turn") > 0 and from ~= to
  end,
})

zhuikong:addEffect("distance", {
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark("tj300__zhuikong_dist-turn"), to.id) then
      return 1
    end
  end,
})

-- 只拼敌人，且手里有 Q 以上的大点、拼完还剩牌
zhuikong:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3]) or 0)
    if not (to and ai:isEnemy(to)) or ai.player:getHandcardNum() < 2 then return false end
    return table.find(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).number >= 12 end) ~= nil
  end,
})

return zhuikong
