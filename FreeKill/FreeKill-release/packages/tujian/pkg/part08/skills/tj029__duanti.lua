-- General: 曹冲 (tj029__caochong) / Skill: 锻体 (tj029__duanti)
-- adapted from ol/pkg/ol_other/skills/duanti.lua (FreeKill community package, GPL-3.0)
local duanti = fk.CreateSkill{
  name = "tj029__duanti",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj029__duanti"] = "锻体",
  [":tj029__duanti"] = "锁定技，当你从牌堆摸牌后，你受到1点伤害。当你发动“称象”时，若你的体力值为全场最低，则持续无限制亮牌直到亮出一张【桃】或【酒】；若你的体力值为全场最高，则持续无限制亮牌直到亮出一张武器牌或伤害牌。",

}

duanti:addEffect(fk.AfterCardsMove, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(duanti.name) then -- 图鉴版没有「体力值大于1」的条件
      for _, move in ipairs(data) do
        if move.to == player and move.moveReason == fk.ReasonDraw then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.DrawPile then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = nil,
      to = player,
      damage = 1,
      skillName = duanti.name,
    }
  end,
})

return duanti
