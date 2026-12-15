-- General: 界于吉 (tj284__jieyuji) / Skill: 爻疑
-- 原创实现。「背置」沿用暗弦（part04）的背置标记：背置牌对所有人都不可见（2026-12-12 用户裁定）。
-- 「真」的判定范围由蛊惑读取（见 tj284__guhuo.lua 的 isTrue）。
local yaoyi = fk.CreateSkill {
  name = "tj284__yaoyi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj284__yaoyi"] = "爻疑",
  [":tj284__yaoyi"] = "锁定技，每轮开始时，你将所有手牌背置并切洗。“蛊惑”中的“真”根据你的当前损失的体力值延伸定义范围。0及以上，牌名或花色相同；1及以上，牌名字数相同；2及以上，同为伤害牌/非伤害牌。",
}

local BACK = "@@tj331__anxian-inhand"

yaoyi:addEffect(fk.RoundStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yaoyi.name) and not player:isKongcheng()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(player:getCardIds("h")) do
      room:setCardMark(Fk:getCardById(id), BACK, 1)
    end
    -- 切洗：打乱手牌顺序
    local hand = player.player_cards[Player.Hand]
    table.shuffle(hand)
  end,
})

return yaoyi
