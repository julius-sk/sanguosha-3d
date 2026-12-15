-- General: tj198__weisunshangxiang (威孙尚香)  Skill: tj198__shuren (淑任)
-- adapted from tenyear/pkg/tenyear_wei/skills/shuren.lua (GPL-3.0)
local tj198__shuren = fk.CreateSkill {
  name = "tj198__shuren",
}

Fk:loadTranslationTable{
  ["tj198__shuren"] = "淑任",
  [":tj198__shuren"] = "出牌阶段限一次，你可以废除一个装备栏，亮出牌堆顶三张牌，你获得其中一张牌并可以令一名其他角色获得其中一张牌，若此装备栏有牌则此技能视为未发动过并你回复1点体力。",

  ["#tj198__shuren"] = "淑任：选择一个装备栏废除",
  ["#tj198__shuren-choose"] = "淑任：选择一名其他角色，令其挑选一张牌获得",

}

tj198__shuren:addEffect("active", {
  anim_type = "support",
  prompt = "#tj198__shuren",
  interaction = function(self, player)
    return UI.OptionBox { options = player:getAvailableEquipSlots(), direct_send = true }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj198__shuren.name, Player.HistoryPhase) < 1 and #player:getAvailableEquipSlots() > 0
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local skillName = tj198__shuren.name
    local player = effect.from
    local slot_name = self.interaction.data
    if not slot_name or not table.contains(player:getAvailableEquipSlots(), slot_name) then return end
    local e_type = Util.convertSubtypeAndEquipSlot(slot_name)
    local recover = (player:getEquipment(e_type) ~= nil)

    room:abortPlayerArea(player, slot_name)
    if player.dead then return end

    if recover then
      player:clearSkillHistory(skillName, Player.HistoryPhase)
      if player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = skillName
        }
        if player.dead then return end
      end
    end

    local cards = room:getNCards(3)
    room:turnOverCardsFromDrawPile(player, cards, skillName)
    room:delay(2000)

    if not player.dead then
      local id = room:askToChooseCard(player, {
        target = player,
        flag = {
          card_data = {
            { skillName, cards }
          }
        },
        skill_name = skillName,
      })

      room:obtainCard(player, id, true, fk.ReasonJustMove, player, skillName)
      table.removeOne(cards, id)
      if not player.dead then
        local targets = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room:getOtherPlayers(player, false),
          skill_name = skillName,
          prompt = "#tj198__shuren-choose",
          cancelable = true,
        })
        if #targets > 0 then
          local to = targets[1]

          id = room:askToChooseCard(to, {
            target = player,
            flag = {
              card_data = {
                { skillName, cards }
              }
            },
            skill_name = skillName,
          })

          room:obtainCard(to, id, true, fk.ReasonJustMove, to, skillName)
        end
      end
    end

    room:cleanProcessingArea(cards, skillName)
  end,
})

-- AI: abolish slots in order of least loss. An equipped slot (horse/treasure) is used only when wounded
-- (lose the equip, recover 1, skill resets); an empty slot only if it is a horse/treasure slot.
-- Then give the second card to a teammate.
local shuren_order = { Player.TreasureSlot, Player.OffensiveRideSlot, Player.DefensiveRideSlot }
tj198__shuren:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    -- the choose-player prompt inside on_use reaches this strategy first: pass it on
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local slots = player:getAvailableEquipSlots()
    local pick
    if player:isWounded() then
      for _, s in ipairs(shuren_order) do
        if table.contains(slots, s) and player:getEquipment(Util.convertSubtypeAndEquipSlot(s)) then
          pick = s break
        end
      end
    end
    if not pick then
      for _, s in ipairs(shuren_order) do
        if table.contains(slots, s) and not player:getEquipment(Util.convertSubtypeAndEquipSlot(s)) then
          pick = s break
        end
      end
    end
    if not pick then return nil end
    return { {}, {}, pick }, 50
  end,
})
tj198__shuren:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:drawCards(p, 1, self.skill_name)
        end)
        if v > best_val then best, best_val = p, v end
      end
    end
    if not best then return {}, 0 end
    return { best }, best_val
  end,
})

return tj198__shuren
