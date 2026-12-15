-- General: 管辂 (tj043__guanlu) / Skill: 卜算
-- original
-- 判断（待用户确认）：
--   * 出牌阶段开始时只观看，不改变顺序；
--   * 结束阶段：声明一个本回合没声明过的值（基本/锦囊/装备，♠♥♣♦，1～5字），从你选的一端摸一张并展示；
--     与声明相同则可以继续声明下一个；不同则观看另一端五张牌，然后此技能本回合失效（用户 2026-12-13 裁定：到本回合结束）。
local bosuan = fk.CreateSkill {
  name = "tj043__bosuan",
}

Fk:loadTranslationTable{
  ["tj043__bosuan"] = "卜算",
  [":tj043__bosuan"] = "出牌阶段开始时，你可以观看牌堆顶或牌堆底的五张牌。结束阶段，你可以声明一种你本回合未曾声明的类别/花色/字数，从牌堆顶或牌堆底摸一张牌并展示。若此牌与你的声明不同，你观看另一端五张牌，然后此技能失效。",

  ["#tj043__bosuan-view"] = "卜算：你可以观看牌堆顶或牌堆底的五张牌",
  ["#tj043__bosuan-declare"] = "卜算：你可以声明一种类别/花色/字数，然后从牌堆顶或牌堆底摸一张牌",
  ["#tj043__bosuan-end"] = "卜算：从牌堆哪一端摸牌？",
  ["#tj043__bosuan-log"] = "%from 声明了 %arg",
  ["#tj043__bosuan-fail"] = "%from 摸到的牌与声明不同，“卜算”失效",
  ["tj043__bosuan_top"] = "牌堆顶",
  ["tj043__bosuan_bottom"] = "牌堆底",
  ["tj043__bosuan_len1"] = "1字",
  ["tj043__bosuan_len2"] = "2字",
  ["tj043__bosuan_len3"] = "3字",
  ["tj043__bosuan_len4"] = "4字",
  ["tj043__bosuan_len5"] = "5字",
}

local ALL = { "basic", "trick", "equip", "log_spade", "log_heart", "log_club", "log_diamond",
  "tj043__bosuan_len1", "tj043__bosuan_len2", "tj043__bosuan_len3", "tj043__bosuan_len4", "tj043__bosuan_len5" }

local function matches(card, decl)
  if decl == "basic" or decl == "trick" or decl == "equip" then
    return card:getTypeString() == decl
  elseif decl:startsWith("log_") then
    return card:getSuitString(true) == decl
  else
    return card:getNameLength() == tonumber(decl:sub(-1))
  end
end

local function askDeclare(player)
  local declared = player:getTableMark("tj043__bosuan_declared-turn")
  local choices = table.filter(ALL, function(c) return not table.contains(declared, c) end)
  if #choices == 0 then return end
  local decl = player.room:askToChoice(player, {
    choices = choices,
    all_choices = table.simpleClone(ALL),
    skill_name = bosuan.name,
    prompt = "#tj043__bosuan-declare",
    cancelable = true,
  })
  if decl ~= "Cancel" then return decl end
end

bosuan:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bosuan.name) and player.phase == Player.Play
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "tj043__bosuan_top", "tj043__bosuan_bottom" },
      skill_name = bosuan.name,
      prompt = "#tj043__bosuan-view",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = event:getCostData(self).choice == "tj043__bosuan_top" and "top" or "bottom"
    room:viewCards(player, { cards = room:getNCards(5, from), skill_name = bosuan.name })
  end,
})

bosuan:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bosuan.name) and player.phase == Player.Finish
  end,
  on_cost = function(self, event, target, player, data)
    local decl = askDeclare(player)
    if decl then
      event:setCostData(self, { decl = decl })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local first = event:getCostData(self).decl
    while player:hasSkill(bosuan.name) and not player.dead do
      local decl = first or askDeclare(player)
      first = nil
      if not decl then return end
      room:addTableMark(player, "tj043__bosuan_declared-turn", decl)
      room:sendLog{ type = "#tj043__bosuan-log", from = player.id, arg = decl, toast = true }
      local side = room:askToChoice(player, {
        choices = { "tj043__bosuan_top", "tj043__bosuan_bottom" },
        skill_name = bosuan.name,
        prompt = "#tj043__bosuan-end",
      })
      local from = side == "tj043__bosuan_top" and "top" or "bottom"
      local ids = player:drawCards(1, bosuan.name, from)
      if not ids or #ids == 0 then return end
      local id = ids[1]
      if table.contains(player:getCardIds("h"), id) then
        player:showCards({ id })
      end
      if not matches(Fk:getCardById(id), decl) then
        room:sendLog{ type = "#tj043__bosuan-fail", from = player.id, toast = true }
        if not player.dead then
          room:viewCards(player, { cards = room:getNCards(5, from == "top" and "bottom" or "top"), skill_name = bosuan.name })
        end
        room:invalidateSkill(player, bosuan.name, "-turn", bosuan.name)
        return
      end
    end
  end,
})

-- AI：出牌阶段看牌堆顶；结束阶段按命中率从高到低声明（不偷看牌堆），总从牌堆顶摸
local DECL_ORDER = { "basic", "tj043__bosuan_len1", "trick", "tj043__bosuan_len4", "tj043__bosuan_len2",
  "log_heart", "log_diamond", "log_spade", "log_club", "equip", "tj043__bosuan_len3", "tj043__bosuan_len5" }
bosuan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj043__bosuan_top") then return { "tj043__bosuan_top" }, 1 end
    for _, d in ipairs(DECL_ORDER) do
      if table.contains(choices, d) then return { d }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return bosuan
