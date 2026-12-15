-- General: 谋陆绩 (tj244__mouluji) / Skill: 慧辨
-- 原创实现。判断：两名角色不能相同，可以包括你自己；你选的是其背面朝上的一张手牌（看不到）；
-- 猜错时这两张牌由各自的拥有者弃置。
local huibian = fk.CreateSkill {
  name = "tj244__huibian",
}

Fk:loadTranslationTable{
  ["tj244__huibian"] = "慧辨",
  [":tj244__huibian"] = "出牌阶段，你可选择两名角色各一张手牌并猜测这两张牌颜色是否相同，若你猜对，你获得并展示这两张牌；若你猜错，你弃置这两张牌且此技能失效至本回合结束。",

  ["#tj244__huibian"] = "慧辨：选择两名有手牌的角色，各选其一张手牌并猜测颜色是否相同",
  ["tj244__huibian_same"] = "颜色相同",
  ["tj244__huibian_diff"] = "颜色不同",
  ["#tj244__huibian_right"] = "%from 猜对了",
  ["#tj244__huibian_wrong"] = "%from 猜错了",
}

huibian:addEffect("active", {
  anim_type = "control",
  prompt = "#tj244__huibian",
  card_num = 0,
  target_num = 2,
  interaction = UI.ComboBox { choices = { "tj244__huibian_same", "tj244__huibian_diff" } },
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected < 2 and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local guess = self.interaction.data or "tj244__huibian_same"
    local ids = {}
    for _, to in ipairs(effect.tos) do
      if to:isKongcheng() then return end
      local id = to == player and table.random(player:getCardIds("h")) or
        room:askToChooseCard(player, { target = to, flag = "h", skill_name = huibian.name })
      table.insert(ids, { to, id })
    end
    local c1, c2 = Fk:getCardById(ids[1][2]), Fk:getCardById(ids[2][2])
    local same = c1.color == c2.color
    local right = (guess == "tj244__huibian_same") == same
    if right then
      room:sendLog{ type = "#tj244__huibian_right", from = player.id }
      local got = { ids[1][2], ids[2][2] }
      room:moveCardTo(got, Card.PlayerHand, player, fk.ReasonPrey, huibian.name, nil, true, player)
      if not player.dead then
        got = table.filter(got, function(id) return table.contains(player:getCardIds("h"), id) end)
        if #got > 0 then player:showCards(got) end
      end
    else
      room:sendLog{ type = "#tj244__huibian_wrong", from = player.id }
      for _, dat in ipairs(ids) do
        if table.contains(dat[1]:getCardIds("h"), dat[2]) then
          room:throwCard(dat[2], huibian.name, dat[1], player)
        end
      end
      room:invalidateSkill(player, huibian.name, "-turn")
    end
  end,
})

-- AI：只选两名有手牌的敌人（猜对得两张、猜错也是弃敌人两张），猜「颜色相同」。
huibian:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 3,
  think = function(self, ai)
    local enemies = table.filter(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end)
    if #enemies < 2 then return end
    table.sort(enemies, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    return { {}, { enemies[1], enemies[2] }, "tj244__huibian_same" }, 150
  end,
})

return huibian
