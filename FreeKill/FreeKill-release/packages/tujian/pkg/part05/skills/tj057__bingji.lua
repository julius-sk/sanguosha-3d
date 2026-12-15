-- 赵俨 (tj057__zhaoyan) / 秉纪 (tj057__bingji)
-- adapted from tenyear/pkg/tenyear_huicui/skills/bingji.lua (FreeKill community package, GPL-3.0)

local tj057__bingji = fk.CreateSkill {
  name = "tj057__bingji",
}

Fk:loadTranslationTable{
  ["tj057__bingji"] = "秉纪",
  [":tj057__bingji"] = "出牌阶段每种花色限一次，若你的手牌均为同一花色，则你可以展示所有手牌（至少一张），然后视为对一名其他角色使用一张任意副类别的【杀】或一张【桃】。",

  ["#tj057__bingji"] = "秉纪：展示所有手牌，视为对一名其他角色使用任意一种【杀】或【桃】",
  ["@tj057__bingji-phase"] = "秉纪",
  ["#tj057__bingji-use"] = "秉纪：视为对一名其他角色使用一张任意一种【杀】或【桃】",

}

-- all slash variants (any sub-category of slash) plus peach
local function bingjiNames()
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("b")) do
    if Fk.all_card_types[name] and Fk.all_card_types[name].trueName == "slash" then
      table.insert(names, name)
    end
  end
  table.insert(names, "peach")
  return names
end

tj057__bingji:addAuxActiveSkill("tj057__bingji_viewas", {
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    local names = bingjiNames()
    return UI.CardNameBox {
      choices = table.filter(names, function(name)
        return not player:prohibitUse(Fk:cloneCard(name, Card.NoSuit, 0, tj057__bingji.name))
      end),
      all_choices = names
    }
  end,
  fix_targets = function(self, player, selected_cards, _, extra_data)
    --UI only，传空表可以让photo不变暗
    if self.interaction.data == nil then return {} end
  end,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 and to_select ~= player and self.interaction.data then
      local card = Fk:cloneCard(self.interaction.data, Card.NoSuit, 0, tj057__bingji.name)
      return player:canUseTo(card, to_select, { bypass_distances = false, bypass_times = true })
    end
  end,
})

tj057__bingji:addEffect("active", {
  anim_type = "control",
  prompt = "#tj057__bingji",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return not player:isKongcheng() and
      not table.contains(player:getTableMark("@tj057__bingji-phase"), Fk:getCardById(player:getCardIds("h")[1]):getSuitString(true)) and
      table.every(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):compareSuitWith(Fk:getCardById(player:getCardIds("h")[1]))
      end)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:addTableMark(player, "@tj057__bingji-phase", Fk:getCardById(player:getCardIds("h")[1]):getSuitString(true))
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    local others = room:getOtherPlayers(player)
    if #others == 0 then return end
    local default_name, to
    for _, name in ipairs(bingjiNames()) do
      local card = Fk:cloneCard(name, Card.NoSuit, 0, tj057__bingji.name)
      to = table.find(others, function(p)
        return player:canUseTo(card, p, { bypass_distances = false, bypass_times = true })
      end)
      if to then
        default_name = name
        break
      end
    end
    if not (default_name and to) then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj057__bingji_viewas",
      prompt = "#tj057__bingji-use",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {
        interaction = default_name,
        targets = { to }
      }
    end
    room:useVirtualCard(dat.interaction, nil, player, dat.targets, tj057__bingji.name, true)
  end
})

-- AI：枚举每种【杀】/【桃】和每个合法目标，推演收益取最高。
-- 出牌阶段：有正收益方案就发动；随后技能里的 askToUseActiveSkill（tj057__bingji_viewas）也先找到这里，返回 { {}, {目标}, 牌名 }。
local function bingjiBest(ai)
  local player = ai.player
  local best, best_val = nil, 0
  for _, name in ipairs(bingjiNames()) do
    local card = Fk:cloneCard(name, Card.NoSuit, 0)
    card.skillName = tj057__bingji.name
    if not player:prohibitUse(card) then
      for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
        if player:canUseTo(card, p, { bypass_distances = false, bypass_times = true }) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = player, tos = { p }, card = card }
          end)
          if v > best_val then best, best_val = { {}, { p }, name }, v end
        end
      end
    end
  end
  return best, best_val
end

tj057__bingji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] ~= "tj057__bingji_viewas" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux then return aux:think(ai) end
        return nil
      end
      return bingjiBest(ai)
    end
    local best, best_val = bingjiBest(ai)
    if not best then return nil end
    return { {}, {} }, best_val
  end,
})

return tj057__bingji
