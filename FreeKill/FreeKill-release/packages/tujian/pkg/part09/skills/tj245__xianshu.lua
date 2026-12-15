-- General: 乐周妃 (tj245__lezhoufei) / Skill: 贤淑
-- adapted from tenyear/pkg/tenyear_huicui/skills/xianshu.lua
local xianshu = fk.CreateSkill {
  name = "tj245__xianshu",
}

Fk:loadTranslationTable{
  ["tj245__xianshu"] = "贤淑",
  [":tj245__xianshu"] = "出牌阶段，你可以将一张“箜篌”牌交给一名其他角色并摸X张牌（X为你与该角色体力值之差且至多为5），若此牌为：红色，且该角色体力值不大于你，该角色回复1点体力；黑色，且该角色体力值不小于你，该角色失去1点体力。",

  ["#tj245__xianshu"] = "贤淑：将一张“箜篌”牌交给其他角色并摸牌",

}

xianshu:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj245__xianshu",
  card_num = 1,
  target_num = 1,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select):getMark("@@tj245__konghou-inhand") > 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local color = Fk:getCardById(effect.cards[1]).color
    room:obtainCard(target, effect.cards, true, fk.ReasonGive, player, xianshu.name)
    if player.dead or target.dead then return end
    local x = math.abs(player.hp - target.hp)
    if x > 0 then
      player:drawCards(math.min(x, 5), xianshu.name)
    end
    if player.dead or target.dead then return end
    if color == Card.Red and target.hp <= player.hp and target:isWounded() and not target.dead then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = xianshu.name,
      }
    elseif color == Card.Black and target.hp >= player.hp then
      room:loseHp(target, 1, xianshu.name)
    end
  end,
})

-- AI: red 箜篌 heals a hurt friend at or below my hp, black 箜篌 costs an enemy at or above my hp 1 hp; otherwise
-- only feed a friend when I draw 2+. 箜篌 do not count toward my hand limit, so plain swaps are not worth it.
xianshu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local me = ai.player
    local best, best_v = nil, 49
    for _, id in ipairs(ai:getEnabledCards()) do
      local color = Fk:getCardById(id).color
      for _, p in ipairs(ai.room:getOtherPlayers(me, false)) do
        local x = math.min(5, math.abs(me.hp - p.hp))
        local v = 30 * x + (ai:isFriend(p) and 20 or -40)
        if color == Card.Red and p.hp <= me.hp and p:isWounded() then
          v = v + (ai:isFriend(p) and 200 or -200)
        elseif color == Card.Black and p.hp >= me.hp then
          v = v + (ai:isFriend(p) and -200 or 200)
        end
        if v > best_v then best, best_v = { { id }, { p } }, v end
      end
    end
    return best, best_v
  end,
})

return xianshu
