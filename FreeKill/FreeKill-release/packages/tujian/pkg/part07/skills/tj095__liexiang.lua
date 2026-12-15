-- General: 威刘备 (tj095__weiliubei) / Skill: 烈骧 (tj095__liexiang)
-- adapted from tenyear/pkg/tenyear_wei/skills/liexiang.lua (FreeKill community package, GPL-3.0)
local tj095__liexiang = fk.CreateSkill{
  name = "tj095__liexiang",
  dynamic_desc = function (self, player, lang)
    if player:getMark("tj095__liexiang-turn") > 0 then
      return "tj095__liexiang_inner:"..player:getMark("tj095__liexiang-turn")
    end
  end
}

Fk:loadTranslationTable {
  ["tj095__liexiang"] = "烈骧",
  [":tj095__liexiang"] = "出牌阶段限一次，你可以摸至多5张牌并对一名其他角色造成1点伤害，若你的手牌数： 1. 大于该角色，本回合你出【杀】次数+1且可交给一名其他角色至多X张牌； 2. 等于该角色，你获得其1张牌且其下回合使用的前X张牌无效； 3. 小于该角色，你失去X点体力，本回合此技能修改为”出牌阶段限两次”且可额外选择X名其他角色。 （X为你选择的摸牌数）",

  [":tj095__liexiang_inner"] = "出牌阶段限两次，你可以摸至多5张牌并对{1}名其他角色各造成1点伤害，若你的手牌：<br>"..
  "大于其，本回合你出【杀】次数+1且可交给一名其他角色至多X张牌；<br>"..
  "等于其，你获得其一张牌且其下回合使用的前X张牌无效；<br>"..
  "小于其，你失去X点体力，本回合此技能可选目标数+X。<br>"..
  "（X为你选择的摸牌数）",

  ["#tj095__liexiang"] = "烈骧：摸至多%arg张牌，选择角色，根据你与其手牌数大小关系执行效果",
  ["#tj095__liexiang-choose"] = "烈骧：选择至多%arg名角色，根据你与其手牌数大小关系执行效果",
  ["#tj095__liexiang-give"] = "烈骧：你可以交给一名其他角色至多 %arg 张牌",
  ["#tj095__liexiang-prey"] = "烈骧：获得 %dest 一张牌",
  ["@tj095__liexiang_buff-turn"] = "烈骧无效",
  ["tj095__liexiang_bigger"] = "你可多出杀",
  ["tj095__liexiang_equal"] = "你获得其牌",
  ["tj095__liexiang_smaller"] = "你失去体力",

}

Fk:addTargetTip{
  name = tj095__liexiang.name,
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable)
    if not selectable then return end
    if player:getHandcardNum() > to_select:getHandcardNum() then
      return "tj095__liexiang_bigger"
    elseif player:getHandcardNum() == to_select:getHandcardNum() then
      return "tj095__liexiang_equal"
    else
      return { { content = "tj095__liexiang_smaller", type = "warning" } }
    end
  end,
}

tj095__liexiang:addEffect("active", {
  anim_type = "drawcard",
  prompt = function (self, player, selected_cards, selected_targets)
    return "#tj095__liexiang:::" .. 5
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local max = player:getMark("tj095__rengu-tmp") > 0 and 2 or 5
    return UI.Spin {
      from = 1,
      to = max,
    }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj095__liexiang.name, Player.HistoryPhase) < 1 + (player:getMark("tj095__liexiang-turn") > 0 and 1 or 0)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local x = self.interaction.data
    player:drawCards(x, tj095__liexiang.name)
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local n = (player:getMark("tj095__rengu-tmp") > 0 and 0 or player:getMark("tj095__liexiang-turn")) + 1
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj095__liexiang.name,
      prompt = "#tj095__liexiang-choose:::"..n,
      cancelable = false,
      target_tip_name = tj095__liexiang.name,
    })
    for _, p in ipairs(tos) do
      if player.dead then return end
      room:damage {
        from = player,
        to = p,
        damage = 1,
        skillName = tj095__liexiang.name,
      }
      if p.dead then
        goto continue
      end

      if player:getHandcardNum() > p:getHandcardNum() then
        room:addPlayerMark(player, MarkEnum.SlashResidue .. "-turn", 1)
        local players, cards, ok = room:askToChooseCardsAndPlayers(player, {
          targets = room:getOtherPlayers(player),
          skill_name = tj095__liexiang.name,
          min_num = 1,
          max_num = 1,
          min_card_num = 1,
          max_card_num = x,
          cancelable = true,
          prompt = "#tj095__liexiang-give:::" .. x,
        })
        -- games 2026-12-13: a reply can come back "ok" with no target (crashed obtainCard), so check both lists
        if ok and #players > 0 and #cards > 0 then
          local to = players[1]
          room:obtainCard(to, cards, false, fk.ReasonGive, player, tj095__liexiang.name)
        end
      elseif player:getHandcardNum() == p:getHandcardNum() then
        if not p:isNude() then
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = tj095__liexiang.name,
            prompt = "#tj095__liexiang-prey::"..p.id,
          })
          room:obtainCard(player, card, false, fk.ReasonPrey, player, tj095__liexiang.name)
        end
        room:addPlayerMark(p, "tj095__liexiang_buff", x)
      else
        room:loseHp(player, x, tj095__liexiang.name, player)
        if player.dead then return end
        if player:getMark("tj095__rengu-tmp") == 0 then
          room:setPlayerMark(player, "tj095__liexiang-turn", x)
        end
      end
      ::continue::
    end
  end,
})

tj095__liexiang:addEffect(fk.TurnStart, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("tj095__liexiang_buff") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@tj095__liexiang_buff-turn", player:getMark("tj095__liexiang_buff"))
    room:setPlayerMark(player, "tj095__liexiang_buff", 0)
  end,
})


tj095__liexiang:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj095__liexiang_buff-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@tj095__liexiang_buff-turn", 1)
    data:setNullified()
  end,
})

-- AI (batch3): draw the maximum, then damage enemies whose hand count is not above ours (never take the
-- "smaller -> lose X hp" branch on purpose). Also answers 仁毂's borrowed use (max 2).
tj095__liexiang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local max = player:getMark("tj095__rengu-tmp") > 0 and 2 or 5
    if not table.find(ai.room:getOtherPlayers(player, false), function(p)
      return ai:isEnemy(p) and p:getHandcardNum() <= player:getHandcardNum() + max
    end) then return nil end
    return { {}, {}, max }, 300
  end,
})
tj095__liexiang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local max = (ai.data[4] or {}).num or 1
    local h = ai.player:getHandcardNum()
    local res = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) and p:getHandcardNum() <= h end)
    table.sort(res, function(a, b) return a.hp < b.hp end)
    if #res == 0 then
      res = table.filter(ai:getEnabledTargets(), function(p) return not ai:isFriend(p) end)
      if #res == 0 then res = { ai:getEnabledTargets()[1] } end
    end
    return table.slice(res, 1, max + 1), 1
  end,
})

return tj095__liexiang
