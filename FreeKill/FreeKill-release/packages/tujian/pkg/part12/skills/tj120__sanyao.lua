-- General: 界马谡 (tj120__jiemasu) / Skill: 散谣
-- adapted from tenyear/pkg/tenyear_ex/skills/sanyao.lua (FreeKill community package, GPL-3.0)；「谣」标记 original
-- 判断（待用户确认）：
--   * 目标是体力值大于你的其他角色（不要求最多），人数等于弃牌数；
--   * 「单目标伤害牌」＝使用时只指定了一个目标的伤害类牌；有「谣」的角色这样用牌时失去「谣」，
--     然后其他所有有「谣」的角色（不论是谁给的）成为额外目标，跳过不能成为目标的角色（如被禁止使用），不检查距离；
--   * 「谣」一直保留到触发为止，与散谣是否还在无关。
local sanyao = fk.CreateSkill {
  name = "tj120__sanyao",
}

Fk:loadTranslationTable{
  ["tj120__sanyao"] = "散谣",
  [":tj120__sanyao"] = "出牌阶段限一次，你可以弃置任意张牌，然后对体力值大于你的等量名其他角色各造成1点伤害且令其获得“谣”标记，这些角色下次使用单目标伤害牌将失去“谣”标记并额外指定有“谣”的角色为目标。",

  ["#tj120__sanyao"] = "散谣：弃置任意张牌，对等量名体力值大于你的其他角色各造成1点伤害并令其获得“谣”",
  ["@@tj120__yao"] = "谣",
  ["#tj120__sanyao-extra"] = "%from 失去“谣”，%to 成为 %arg 的额外目标",
}

local YAO = "@@tj120__yao"

sanyao:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj120__sanyao",
  min_card_num = 1,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(sanyao.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected < #selected_cards and to_select ~= player and to_select.hp > player.hp
  end,
  feasible = function(self, player, selected, selected_cards)
    return #selected == #selected_cards and #selected > 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, sanyao.name, player, player)
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not p.dead then
        room:damage{ from = player, to = p, damage = 1, skillName = sanyao.name }
        if not p.dead then
          room:setPlayerMark(p, YAO, 1)
        end
      end
    end
  end,
})

sanyao:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark(YAO) > 0 and data.card.is_damage_card and #data.tos == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, YAO, 0)
    local extra = table.filter(room.alive_players, function(p)
      return p:getMark(YAO) > 0 and not table.contains(data.tos, p) and not player:isProhibited(p, data.card)
    end)
    if #extra == 0 then return end
    room:sortByAction(extra)
    for _, p in ipairs(extra) do
      data:addTarget(p)
    end
    room:sendLog{
      type = "#tj120__sanyao-extra",
      from = player.id,
      to = table.map(extra, Util.IdMapper),
      arg = data.card:toLogString(),
      toast = true,
    }
  end,
})

-- AI：每名体力大于你的敌人各弃一张最不值钱的牌（不弃【桃】），收益为伤害收益减牌价
local U12 = require "packages.tujian.pkg.part12.p12_util"
sanyao:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local tos = table.filter(player.room.alive_players, function(p)
      return p ~= player and p.hp > player.hp and ai:isEnemy(p)
    end)
    local cards = table.filter(player:getCardIds("he"), function(id)
      return not player:prohibitDiscard(id) and Fk:getCardById(id).trueName ~= "peach"
    end)
    local n = math.min(#tos, #cards, 2)
    if n == 0 then return end
    tos = table.slice(tos, 1, n + 1)
    local v = ai:getBenefitOfEvents(function(logic)
      for _, p in ipairs(tos) do logic:damage { from = player, to = p, damage = 1, skillName = self.skill_name } end
    end) - 60 * n
    return { U12.aiCheapest(ai, cards, n), tos }, v
  end,
})

return sanyao
