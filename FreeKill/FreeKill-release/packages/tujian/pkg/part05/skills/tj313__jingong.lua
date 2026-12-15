-- General: tj313__zuwangyun (族王允)  Skill: 矜功
-- 改编自手杀 王允〖矜功〗(packages/mobile/pkg/mobile_sp/skills/jingong.lua, GPL-3.0)
-- 与官方的区别：固定三选一（美人计/笑里藏刀/借刀杀人），每种每个出牌阶段限一次，没有失去体力的后果。
-- 【美人计】【笑里藏刀】用 gamemode 包的 honey_trap / daggar_in_smile（文字与网站专属牌一致）。

local jingong = fk.CreateSkill {
  name = "tj313__jingong",
}

Fk:loadTranslationTable{
  ["tj313__jingong"] = "矜功",
  [":tj313__jingong"] = "出牌阶段每种锦囊各限一次，你可以将一张装备牌或【杀】当【美人计】，【笑里藏刀】或【借刀杀人】使用。",

  ["#tj313__jingong"] = "矜功：你可以将一张装备牌或【杀】当【美人计】【笑里藏刀】或【借刀杀人】使用（每种每阶段限一次）",
}

local all_names = { "honey_trap", "daggar_in_smile", "collateral" }

local function names(player)
  local used = player:getTableMark("tj313__jingong-phase")
  return table.filter(all_names, function(n)
    return Fk.all_card_types[n] ~= nil and not table.contains(used, n)
  end)
end

jingong:addEffect("viewas", {
  anim_type = "control",
  prompt = "#tj313__jingong",
  interaction = function(self, player)
    return UI.CardNameBox { choices = names(player), all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = "slash|.|.|.|.|equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not table.contains(names(player), self.interaction.data) then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = jingong.name
    return card
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "tj313__jingong-phase", use.card.name)
  end,
  enabled_at_play = function(self, player)
    return #names(player) > 0
  end,
})

-- AI：三种牌逐个试，挑最便宜的子牌；美人计/笑里藏刀没有牌 AI，手算结果
local function jgValue(ai, name, card, targets, sub)
  local player = ai.player
  local to = targets[1]
  if name == "daggar_in_smile" then
    return ai:getBenefitOfEvents(function(logic)
      if to:isWounded() then logic:drawCards(to, math.min(to:getLostHp(), 5), jingong.name) end
      logic:damage { from = player, to = to, damage = 1, skillName = jingong.name }
    end)
  elseif name == "honey_trap" then
    local my = player:getHandcardNum() - (table.contains(player:getCardIds("h"), sub) and 1 or 0)
    local th = to:getHandcardNum()
    local k = math.min(th, #table.filter(ai.room.alive_players, function(p) return p:isFemale() end))
    my, th = my + k, th - k
    if my == th then return 0 end
    local from, victim = player, to
    if my > th then from, victim = to, player end
    return ai:getBenefitOfEvents(function(logic)
      logic:damage { from = from, to = victim, damage = 1, skillName = jingong.name }
    end)
  end
  return ai:getBenefitOfEvents(function(logic)
    logic:useCard { from = player, tos = targets, card = card }
  end)
end

jingong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local spec = Fk.skills[self.skill_name]:interaction(ai.player)
    local best, best_val = nil, 0
    for _, name in ipairs(spec and spec.choices or {}) do
      ai.handler:update("Interaction", "1", "update", name)
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value")
      local id = cards[1]
      if id then
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = jgValue(ai, name, card, targets, id) - ai:getCardValue(id, "keep_value") / 10
              if v > best_val then best, best_val = { { id }, targets, name }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(id, false)
      end
    end
    return best, best_val
  end,
})

return jingong
