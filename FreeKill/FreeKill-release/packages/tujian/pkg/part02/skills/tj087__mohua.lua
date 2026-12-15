-- General: 徐妏 (tj087__xuwen) / Skill: 摹画 (tj087__mohua)
-- adapted from tenyear/pkg/tenyear_huicui/skills/mohua.lua (FreeKill community package, GPL-3.0)
local tj087__mohua = fk.CreateSkill {
  name = "tj087__mohua",
}

Fk:loadTranslationTable {
  ["tj087__mohua"] = "摹画",
  [":tj087__mohua"] = "每轮限一次，其他角色回合结束时，你可以依序使用其出牌阶段内使用过的同名基本或普通锦囊牌，且视为该角色使用这些牌，若此牌目标与其使用该牌时的目标有相同，你摸此牌相同目标数张牌。",

  ["#tj087__mohua-invoke"] = "摹画：你可以依次使用 %dest 出牌阶段用过的牌名的牌（视为该角色使用）",
  ["#tj087__mohua-use"] = "摹画：你可以使用 %arg （视为由%src使用）",

}

tj087__mohua:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    if target ~= player and player:hasSkill(tj087__mohua.name) and
      player:usedSkillTimes(tj087__mohua.name, Player.HistoryRound) == 0 and not target.dead then
      local room = player.room
      local uses = {}
      local phase_ids = {}
      room.logic:getEventsOfScope(GameEvent.Phase, 1, function(e)
        if e.data.phase == Player.Play then
          table.insert(phase_ids, { e.id, e.end_id })
        end
      end, Player.HistoryTurn)
      if #phase_ids == 0 then return end
      room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local in_play = false
        for _, ids in ipairs(phase_ids) do
          if #ids == 2 and e.id > ids[1] and e.id < ids[2] then
            in_play = true
            break
          end
        end
        if in_play then
          local use = e.data
          if use.from == target and (use.card.type == Card.TypeBasic or use.card:isCommonTrick()) then
            table.insert(uses, use)
          end
        end
      end, Player.HistoryTurn)
      if #uses > 0 then
        event:setCostData(self, { extra_data = uses })
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local uses = event:getCostData(self).extra_data
    if player.room:askToSkillInvoke(player, {
      skill_name = tj087__mohua.name,
      prompt = "#tj087__mohua-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target }, extra_data = uses })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local uses = event:getCostData(self).extra_data
    for _, use in ipairs(uses) do
      if player.dead or target.dead then break end
      local name = use.card.trueName
      -- 图鉴自制牌（如 tj__debate）的真名不是注册过的牌名，cloneCard 会报错；这类牌按原牌名克隆（games 2026-12-13）
      local cname = (Fk.all_card_types[name] and not use.card.name:startsWith("tj")) and name or use.card.name
      local card = Fk:cloneCard(cname)
      card:setVSPattern(nil, nil, ".")

      if card.is_passive or not target:canUse(card, { bypass_times = (name == "slash") }) then break end

      local params = { ---@type AskToUseCardParams
        skill_name = tj087__mohua.name,
        pattern = name,
        -- 角色 id 放在 %src 位：电脑询问【桃】时按 prompt 第二段取角色（games 2026-12-13，放 %dest 位时会报 targetTwo nil）
        prompt = "#tj087__mohua-use:" .. target.id .. "::" .. cname,
        cancelable = true,
        extra_data = {
          bypass_times = (name == "slash"),
          fix_user = target.id,
          tj087__mohua_tips = table.map(use.tos, Util.IdMapper)
        }
      }
      local new_use = room:askToUseCard(player, params)
      if not new_use then break end
      new_use.from = target
      new_use.extra_data = new_use.extra_data or {}
      new_use.extra_data.tj087__mohua_data = { from = player, tos = use.tos }
      room:useCard(new_use)
      if player.dead or target.dead then break end
    end
  end,
})

tj087__mohua:addEffect(fk.TargetSpecified, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj087__mohua.name) and data.firstTarget and #data.use.tos > 0 then
      local tj087__mohua_data = (data.extra_data or {}).tj087__mohua_data
      return tj087__mohua_data and tj087__mohua_data.from == player and table.hasIntersection(data.use.tos, tj087__mohua_data.tos)
    end
  end,
  on_use = function(self, event, target, player, data)
    -- draw one card per target shared with the original use
    local mohua_data = data.extra_data.tj087__mohua_data
    local n = #table.filter(data.use.tos, function (p)
      return table.contains(mohua_data.tos, p)
    end)
    player:drawCards(n, tj087__mohua.name)
  end,
})

tj087__mohua:addEffect("targetmod", {
  target_tip_func = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if extra_data and extra_data.tj087__mohua_tips then
      local tips = {}
      if extra_data.fix_user == to_select.id then
        table.insert(tips, { content = "use_from", type = "normal" })
      end
      if table.contains(extra_data.tj087__mohua_tips, to_select.id) then
        table.insert(tips, { content = "use_to", type = "warning" })
      end
      return tips
    end
  end
})


-- AI: always invoke; each follow-up askToUseCard is judged by the engine (it may decline any card).
tj087__mohua:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj087__mohua
