-- General: tj168__zhaozhi (赵直)  Skill: tj168__mengjie (梦解)
-- adapted from tenyear/tenyear_huicui/skills/mengjiez.lua
local mengjiez = fk.CreateSkill {
  name = "tj168__mengjie",
}

Fk:loadTranslationTable{
  ["tj168__mengjie"] = "梦解",
  [":tj168__mengjie"] = "一名角色的回合结束时，若其本回合完成了其标记所示内容，则你根据其属性执行以下效果：武勇，对一名其他角色造成1点伤害；刚硬，选择一名角色回复1点体力；多谋，摸两张牌；果决，弃置一名角色区域内至多两张牌；仁智，令一名其他角色将手牌摸至体力上限（最多摸五张）。",

  ["#mengjiez1-invoke"] = "梦解：对一名其他角色造成1点伤害",
  ["#mengjiez2-invoke"] = "梦解：选择一名角色，令其回复1点体力",
  ["#mengjiez4-invoke"] = "梦解：弃置一名角色区域内至多两张牌",
  ["#mengjiez5-invoke"] = "梦解：令一名其他角色将手牌摸至体力上限（至多摸五张）",

}

local U = require "packages.utility.utility"

mengjiez:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mengjiez.name) and target:getMark("tj168__tongguan_info") ~= 0 then
      local room = player.room
      local mark = target:getMark("tj168__tongguan_info")
      if mark == "tg_wuyong" then
        return #room.logic:getActualDamageEvents(1, function(e)
          return e.data.from == target
        end) > 0
      elseif mark == "tg_gangying" then
        if target:getHandcardNum() > target.hp then return true end
        return #room.logic:getEventsOfScope(GameEvent.Recover, 1, function(e)
          return e.data.who == target
        end, Player.HistoryTurn) > 0
      elseif mark == "tg_duomou" then
        local phase_events = room.logic:getEventsOfScope(GameEvent.Phase, 1, function (e)
          return e.data.phase == Player.Draw
        end, Player.HistoryTurn)
        return #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
          if not table.find(phase_events, function (phase_event)
            return e.id > phase_event.id and e.id < phase_event.end_id
          end) then
            for _, move in ipairs(e.data) do
              if move.to == target and move.moveReason == fk.ReasonDraw then
                return true
              end
            end
          end
        end, Player.HistoryTurn) > 0
      elseif mark == "tg_guojue" then
        return #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
          for _, move in ipairs(e.data) do
            if move.from ~= target and move.proposer == target and
              (move.moveReason == fk.ReasonDiscard or move.moveReason == fk.ReasonPrey) and
              table.find(move.moveInfo, function(info)
                return info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip
              end) then
              return true
            end
          end
        end, Player.HistoryTurn) > 0
      elseif mark == "tg_renzhi" then
        return #room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
          for _, move in ipairs(e.data) do
            if (move.from == target or move.proposer == target) and move.to and
              move.to ~= move.from and move.moveReason == fk.ReasonGive then
              return true
            end
          end
        end, Player.HistoryTurn) > 0
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = target:getMark("tj168__tongguan_info")
    if mark == "tg_duomou" then
      player:drawCards(2, mengjiez.name)
    else
      local targets = room:getOtherPlayers(player, false)
      local prompt = "#mengjiez1-invoke"
      if mark == "tg_gangying" then
        targets = room:getAlivePlayers(false)
        prompt = "#mengjiez2-invoke"
      elseif mark == "tg_guojue"  then
        prompt = "#mengjiez4-invoke"
        targets = table.filter(room.alive_players, function (p)
          return not p:isAllNude()
        end)
      elseif mark == "tg_renzhi" then
        prompt = "#mengjiez5-invoke"
        targets = table.filter(room:getOtherPlayers(player, false), function (p)
          return p:getHandcardNum() < p.maxHp
        end)
      end
      if #targets == 0 then return false end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = mengjiez.name,
        prompt = prompt,
        cancelable = false,
      })[1]
      if not to then return false end
      if mark == "tg_wuyong" then
        room:damage{
          from = player,
          to = to,
          damage = 1,
          skillName = mengjiez.name,
        }
      elseif mark == "tg_gangying" then
        if to:isWounded() then
          room:recover{
            who = to,
            num = 1,
            recoverBy = player,
            skillName = mengjiez.name
          }
        end
      elseif mark == "tg_guojue" then
        local cards = room:askToChooseCards(player, {
          target = to,
          min = 1,
          max = 2,
          flag = "hej",
          skill_name = mengjiez.name,
        })
        room:throwCard(cards, mengjiez.name, to, player)
      elseif mark == "tg_renzhi" then
        to:drawCards(math.min(5, to.maxHp - to:getHandcardNum()), mengjiez.name)
      end
    end
    U.showPrivateMark(target, ":tj168__tongguan")
  end,
})

mengjiez:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if table.every(room.alive_players, function (p)
    return not p:hasSkill(mengjiez.name, true)
  end) then
    for _, p in ipairs(room.alive_players) do
      room:setPlayerMark(p, "@[private]:tj168__tongguan", 0)
    end
  end
end)

-- 选人不可取消：按提示判断是哪种效果，挑收益最大的角色（伤害→敌，回血/摸牌→友，弃牌→敌或有判定牌的友）
mengjiez:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local prompt, me = ai.data[2] or "", ai.player
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 1, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        if prompt:startsWith("#mengjiez1") then
          logic:damage { from = me, to = p, damage = 1, skillName = self.skill_name }
        elseif prompt:startsWith("#mengjiez2") then
          if p:isWounded() then logic:recover { who = p, num = 1, recoverBy = me, skillName = self.skill_name } end
        elseif prompt:startsWith("#mengjiez4") then
          local ids = (me:isFriend(p) and #p:getCardIds("j") > 0) and p:getCardIds("j") or p:getCardIds("he")
          logic:throwCard(table.slice(ids, 1, 3), self.skill_name, p, me)
        elseif prompt:startsWith("#mengjiez5") then
          logic:drawCards(p, math.min(5, p.maxHp - p:getHandcardNum()), self.skill_name)
        end
      end,
    }
  end,
})

return mengjiez
