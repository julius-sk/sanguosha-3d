-- General: tj262__panshu (潘淑)  Skill: 织纴
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhiren.lua (FreeKill community package, GPL-3.0)

local tj262__zhiren = fk.CreateSkill {
  name = "tj262__zhiren",
}

Fk:loadTranslationTable{
  ["tj262__zhiren"] = "织纴",
  [":tj262__zhiren"] = "每个回合内，当你使用本回合的第一张非转化牌时，你可以执行对应效果，若X不小于（X为此牌牌名字数）：1，观看牌堆顶X张牌并以任意顺序放回牌堆顶或牌堆底；2，至多弃置场上的一张装备牌和一张延时锦囊牌；3，获得1点护甲；4，摸三张牌，5，增加1点体力上限和手牌上限",

  ["#tj262__zhiren-invoke"] = "织纴：是否执行牌名字数（%arg）对应的各项效果？",
  ["#tj262__zhiren1-choose"] = "织纴：你可以弃置场上一张装备牌",
  ["#tj262__zhiren2-choose"] = "织纴：你可以弃置场上一张延时锦囊牌",

}

tj262__zhiren:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj262__zhiren.name) and not data.card:isConverted() and
      player:usedSkillTimes(tj262__zhiren.name, Player.HistoryTurn) == 0 then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.from == player and not use.card:isConverted()
      end, Player.HistoryTurn)
      return #use_events == 1 and use_events[1].data == data
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj262__zhiren.name,
      prompt = "#tj262__zhiren-invoke:::" .. data.card:getNameLength(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = data.card:getNameLength()
    room:askToGuanxing(player, {
      cards = room:getNCards(n),
      skill_name = tj262__zhiren.name,
    })
    if n > 1 then
      local targets = table.filter(room.alive_players, function(p)
        return #p:getCardIds("e") > 0
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj262__zhiren1-choose",
          skill_name = tj262__zhiren.name,
        })
        if #to > 0 then
          local id = room:askToChooseCard(player, {
            target = to[1],
            flag = "e",
            skill_name = tj262__zhiren.name,
          })
          room:throwCard(id, tj262__zhiren.name, to[1], player)
          if player.dead then return end
        end
      end
      targets = table.filter(room.alive_players, function(p)
        return #p:getCardIds("j") > 0
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj262__zhiren2-choose",
          skill_name = tj262__zhiren.name,
        })
        if #to > 0 then
          local id = room:askToChooseCard(player, {
            target = to[1],
            flag = "j",
            skill_name = tj262__zhiren.name,
          })
          room:throwCard(id, tj262__zhiren.name, to[1], player)
          if player.dead then return end
        end
      end
    end
    if n > 2 then
      room:changeShield(player, 1)
      if player.dead then return end
    end
    if n > 3 then
      player:drawCards(3, tj262__zhiren.name)
      if player.dead then return end
    end
    if n > 4 then
      room:changeMaxHp(player, 1)
      if player.dead then return end
      room:addPlayerMark(player, "tj262__zhiren_maxcards", 1)
    end
  end,
})

-- 第5项增加的手牌上限（永久）
tj262__zhiren:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark("tj262__zhiren_maxcards")
  end,
})

tj262__zhiren:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 弃装备：敌人；弃延时锦囊：友方
tj262__zhiren:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local wantFriend = (ai.data[2] or ""):startsWith("#tj262__zhiren2")
    for _, p in ipairs(ai:getEnabledTargets()) do
      if (wantFriend and ai:isFriend(p)) or (not wantFriend and ai:isEnemy(p)) then return { p }, 1 end
    end
    return {}, 0
  end,
})

return tj262__zhiren
