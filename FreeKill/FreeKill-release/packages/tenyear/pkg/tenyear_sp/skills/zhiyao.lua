
local zhiyao = fk.CreateSkill {
  name = "zhiyao",
}

Fk:loadTranslationTable{
  ["zhiyao"] = "制肴",
  [":zhiyao"] = "出牌阶段限一次，你可以弃置至多五张牌并进行等量次判定，"..
  "若弃置牌中有【桃】、【酒】、【五谷丰登】、【顺手牵羊】、坐骑牌，每有一张额外判定一次，若判定结果为："..
  "<font color='red'>♦</font>，你令一名角色受到1点火焰伤害；♠，你令一名角色随机弃置两张牌；"..
  "♣，你令一名角色获得此判定牌并摸一张牌；<font color='red'>♥</font>，你令一名角色回复1点体力。",

  ["#zhiyao"] = "制肴：弃置任意张牌并进行等量次判定，每有一张食物牌额外判定一次，根据花色令角色执行效果",
  ["#zhiyao-diamond"] = "制肴：令一名角色受到1点火焰伤害",
  ["#zhiyao-spade"] = "制肴：令一名角色随机弃置两张牌",
  ["#zhiyao-club"] = "制肴：令一名角色获得此%arg并摸一张牌",
  ["#zhiyao-heart"] = "制肴：令一名角色回复1点体力",

  ["$zhiyao1"] = "人间烟火气，半是菜饭香。",
  ["$zhiyao2"] = "洗盏烹鲜鲤，岁岁年年庆有余。",
}

zhiyao:addEffect("active", {
  anim_type = "support",
  prompt = "#zhiyao",
  min_card_num = 1,
  max_card_num = 5,
  target_num = 0,
  can_use = function (self, player)
    return player:usedSkillTimes(zhiyao.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 5 and not player:prohibitDiscard(to_select)
  end,
  on_use = function(self, room, effect)
    local toThrow = effect.cards
    local player = effect.from
    local skillName = zhiyao.name
    local x = #toThrow
    for _, id in ipairs(toThrow) do
      local card = Fk:getCardById(id)
      if table.contains({ "peach", "analeptic", "snatch", "amazing_grace" }, card.trueName) or
        table.contains({ Card.SubtypeDefensiveRide, Card.SubtypeOffensiveRide }, card.sub_type) then
        x = x + 1
      end
    end
    room:throwCard(toThrow, skillName, player, player)
    for _ = 1, x do
      if player.dead then return end
      local judge = {
        who = player,
        reason = skillName,
        pattern = {}
      }
      for _, suit in ipairs({ "heart", "diamond", "club", "spade" }) do
        judge.pattern[".|.|" .. suit] = suit
      end
      room:judge(judge)
      if player.dead then return end
      if judge.results then
        if table.contains(judge.results, "heart") then
          local to = room:askToChoosePlayers(player, {
            min_num = 1,
            max_num = 1,
            targets = room:getAlivePlayers(false),
            skill_name = zhiyao.name,
            prompt = "#zhiyao-heart",
            cancelable = false,
          })[1]
          if to:isWounded() then
            room:recover {
              who = to,
              num = 1,
              skillName = skillName,
              recoverBy = player,
            }
          end
        elseif table.contains(judge.results, "diamond") then
          local to = room:askToChoosePlayers(player, {
            min_num = 1,
            max_num = 1,
            targets = room:getAlivePlayers(false),
            skill_name = zhiyao.name,
            prompt = "#zhiyao-diamond",
            cancelable = false,
          })[1]
          room:damage {
            to = to,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = skillName,
          }
        elseif table.contains(judge.results, "club") then
          if judge.card and table.contains(room.discard_pile, judge.card.id) then
            local to = room:askToChoosePlayers(player, {
              min_num = 1,
              max_num = 1,
              targets = room:getAlivePlayers(false),
              skill_name = zhiyao.name,
              prompt = "#zhiyao-club:::"..judge.card:toLogString(),
              cancelable = false,
            })[1]
            room:obtainCard(to, judge.card, true, fk.ReasonJustMove, to, skillName)
            if not to.dead then
              to:drawCards(1, zhiyao.name)
            end
          end
        elseif table.contains(judge.results, "spade") then
            local to = room:askToChoosePlayers(player, {
              min_num = 1,
              max_num = 1,
              targets = room:getAlivePlayers(false),
              skill_name = zhiyao.name,
              prompt = "#zhiyao-spade",
              cancelable = false,
            })[1]
          local cards = table.filter(to:getCardIds("he"), function(id)
            return not to:prohibitDiscard(id)
          end)
          if #cards > 0 then
            room:throwCard(room:tableRandomPick(cards, 2), skillName, to, to)
          end
        end
      end
    end
  end,
})

return zhiyao
