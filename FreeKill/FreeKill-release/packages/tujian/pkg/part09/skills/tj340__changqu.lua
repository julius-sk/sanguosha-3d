-- General: 王濬 (tj340__wangjun) / Skill: 长驱
-- adapted from tenyear/pkg/tenyear_huicui/skills/changqu.lua
local changqu = fk.CreateSkill {
  name = "tj340__changqu",
}

Fk:loadTranslationTable{
  ["tj340__changqu"] = "长驱",
  [":tj340__changqu"] = "出牌阶段各限一次，你可以选择你的上家或下家并选择一名终止角色，令起始角色选择一项：1.交给你X张手牌，然后令此方向的下一名角色也选择一项执行；2.下一次受到的属性伤害+X并横置武将牌（X为此次第一项被选择过的次数，至少为1）。",

  ["#tj340__changqu"] = "长驱：从上家或下家开始选择座次连续的角色，这些角色选择交给你牌或受到伤害增加",
  ["@@battleship"] = "战舰",
  ["#tj340__changqu-card"] = "长驱：交给 %src %arg张手牌以使战舰驶向下一名角色",
  ["@tj340__changqu"] = "长驱",

}

changqu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj340__changqu",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    -- once per phase for each direction (previous / next player)
    return player:getMark("tj340__changqu_next-phase") == 0 or player:getMark("tj340__changqu_last-phase") == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if to_select == player then return end
    if #selected == 0 then
      return (to_select:getNextAlive() == player and player:getMark("tj340__changqu_last-phase") == 0) or
        (player:getNextAlive() == to_select and player:getMark("tj340__changqu_next-phase") == 0)
    else
      if table.contains(selected, player:getNextAlive()) then
        if selected[#selected]:getNextAlive() == to_select then
          return true
        end
      end
      if selected[1]:getNextAlive() == player then
        if to_select:getNextAlive() == selected[#selected] then
          return true
        end
      end
    end
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected > 0 then
      if not (selected[1]:getNextAlive() == player or player:getNextAlive() == selected[1]) then return false end
      if #selected == 1 then return true end
      if selected[1]:getNextAlive() == player then
        for i = 1, #selected - 1, 1 do
          if selected[i + 1]:getNextAlive() ~= selected[i] then
            return false
          end
        end
        return true
      end
      if player:getNextAlive() == selected[1] then
        for i = 1, #selected - 1, 1 do
          if selected[i]:getNextAlive() ~= selected[i + 1] then
            return false
          end
        end
        return true
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if effect.tos[1] == player:getNextAlive() and player:getMark("tj340__changqu_next-phase") == 0 then
      room:setPlayerMark(player, "tj340__changqu_next-phase", 1)
    else
      room:setPlayerMark(player, "tj340__changqu_last-phase", 1)
    end
    local n = 0
    for _, target in ipairs(effect.tos) do
      if not target.dead then
        room:setPlayerMark(target, "@@battleship", 1)
        local cards = {}
        local x = math.max(n, 1)
        if target:getHandcardNum() >= x then
          cards = room:askToCards(target, {
            min_num = x,
            max_num = x,
            include_equip = false,
            skill_name = changqu.name,
            cancelable = true,
            prompt = "#tj340__changqu-card:"..player.id.."::"..x,
          })
        end
        if #cards > 0 then
          room:obtainCard(player, cards, false, fk.ReasonGive, target, changqu.name)
          n = n + 1
        else
          room:doIndicate(player, {target})
          room:addPlayerMark(target, "@tj340__changqu", x)
          room:setPlayerMark(target, "@@battleship", 0)
          if not target.chained then
            target:setChainState(true)
          end
          break
        end
        room:setPlayerMark(target, "@@battleship", 0)
      end
      if player.dead then return end
    end
  end,
})

changqu:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj340__changqu") > 0 and data.damageType ~= fk.NormalDamage
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@tj340__changqu"))
    player.room:setPlayerMark(player, "@tj340__changqu", 0)
  end,
})

-- AI: 从上家或下家起，连续选敌人（遇到友方停止）；被问交牌时友方交（X≤2），敌方拒绝
changqu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 5,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local best, best_n = nil, 0
    local dirs = {}
    if player:getMark("tj340__changqu_next-phase") == 0 then table.insert(dirs, "next") end
    if player:getMark("tj340__changqu_last-phase") == 0 then table.insert(dirs, "last") end
    for _, dir in ipairs(dirs) do
      local run, cur = {}, player
      while true do
        cur = dir == "next" and cur:getNextAlive() or cur:getLastAlive()
        if cur == player or not ai:isEnemy(cur) then break end
        table.insert(run, cur)
      end
      if #run > best_n then best, best_n = run, #run end
    end
    if best then return { {}, best }, 40 * best_n end
  end,
})
changqu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local src = parts[2] and ai.room:getPlayerById(tonumber(parts[2]))
    if not (src and ai:isFriend(src)) or data.num > 2 then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards < data.num then return {}, 0 end
    return table.slice(cards, 1, data.num + 1), 1
  end,
})

return changqu
