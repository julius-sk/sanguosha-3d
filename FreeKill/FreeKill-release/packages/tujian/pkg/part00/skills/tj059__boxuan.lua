-- General: 夏侯玄 (tj059__xiahouxuan)
-- Skill: 博玄 (tj059__boxuan)
-- adapted from tenyear/pkg/tenyear_huicui/skills/boxuan.lua (GPL-3.0)
local tj059__boxuan = fk.CreateSkill {
  name = "tj059__boxuan",
}

Fk:loadTranslationTable{
  ["tj059__boxuan"] = "博玄",
  [":tj059__boxuan"] = "当你使用指定其他角色为目标的手牌结算结束后，你可以展示牌堆底的三张牌，若展示牌中有牌与你使用的牌：牌名字数相同，你摸一张牌；花色相同，你可以弃置一名其他角色一张牌；类别相同，你可以使用一张展示牌。",

  ["#tj059__boxuan-discard"] = "博玄：你可以弃置一名其他角色的一张牌",
  ["#tj059__boxuan-use"] = "博玄：你可以使用其中一张牌",
  ["#tj059__boxuan-put"] = "博玄：是否将%arg置于牌堆底？",
}

tj059__boxuan:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(tj059__boxuan.name) and
      data:isUsingHandcard(player) and
      (
        player:usedSkillTimes("tj059__guilin", Player.HistoryGame) > 0 and
        #data.tos > 0 or
        table.find(data.tos, function (p)
          return p ~= player
        end)
      )
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:getNCards(3, "bottom")
    room:showCards(cards)
    --FIXME: 展示后应当置入处理区，但是由于不想桌面上出现两倍的牌，暂且不做
    if table.find(cards, function(id)
      return data.card:getNameLength() == Fk:getCardById(id):getNameLength()
    end) then
      player:drawCards(1, tj059__boxuan.name)
      if player.dead then return end
    end
    if table.find(cards, function(id)
      return data.card:compareSuitWith(Fk:getCardById(id))
    end) then
      local targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          skill_name = tj059__boxuan.name,
          min_num = 1,
          max_num = 1,
          targets = targets,
          prompt = "#tj059__boxuan-discard",
          cancelable = true,
        })
        if #to > 0 then
          local id = room:askToChooseCard(player, {
            target = to[1],
            flag = "he",
            skill_name = tj059__boxuan.name,
          })
          room:throwCard(id, tj059__boxuan.name, to[1], player)
          if player.dead then return end
        end
      end
    end
    if table.find(cards, function(id)
      return data.card.type == Fk:getCardById(id).type
    end) then
      room:askToUseRealCard(player, {
        pattern = cards,
        skill_name = tj059__boxuan.name,
        prompt = "#tj059__boxuan-use",
        extra_data = {
          bypass_times = false,
          extraUse = false,
          expand_pile = cards,
        },
      })
    end
  end,
})

-- AI：展示没有代价，总是发动；弃牌选牌最多的敌人（没有就不弃）；使用展示牌走 userealcard_skill 自带的策略。
tj059__boxuan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj059__boxuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj059__boxuan
