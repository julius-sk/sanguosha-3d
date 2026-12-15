-- General: 谋葛玄 (tj238__mougexuan) / Skill: 习术 (tj238__xishu)
-- 图鉴原创
local X = require "packages.tujian.pkg.part08.xishu_util"

local xishu = fk.CreateSkill {
  name = "tj238__xishu",
}

Fk:loadTranslationTable{
  ["tj238__xishu"] = "习术",
  [":tj238__xishu"] = "出牌阶段每项各限一次：1.你可以♦字母牌当【斗转星移】使用；2.你可以将♥字母牌当【李代桃僵】使用。3.你可以将♠字母牌当【偷梁换柱】使用；4.你可以将♣字母牌当【移花接木】使用。",

  ["#tj238__xishu"] = "习术：将一张字母牌（A、J、Q、K）按花色当【斗转星移】/【李代桃僵】/【偷梁换柱】/【移花接木】使用",
  ["#tj238__xishu-invoke"] = "习术：你可以将一张字母牌按花色转化使用",
}

xishu:addEffect("viewas", {
  anim_type = "special",
  pattern = "tj179__time_flying,tj179__substituting,tj__replace_fake,graft_flower",
  prompt = "#tj238__xishu",
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and X.usable(player, to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return X.viewAs(player, cards[1])
  end,
  before_use = function(self, player, use)
    local id = use.card.subcards[1]
    if id then
      player.room:setPlayerMark(player, "tj238__xishu_" .. Fk:getCardById(id):getSuitString() .. "-phase", 1)
    end
  end,
  enabled_at_play = function(self, player)
    return not player:isNude()
  end,
  enabled_at_response = Util.FalseFunc,
})

-- AI：出牌阶段把字母牌按花色转化，只对敌人使用（四种牌都是对目标不利的）
xishu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local best, best_v = nil, 0
    for _, id in ipairs(ai:getEnabledCards()) do
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for _, p in ipairs(ai:getEnabledTargets()) do
          if ai:isEnemy(p) then
            local v = 80
            if card.name == "tj179__time_flying" then
              v = ai:getBenefitOfEvents(function(logic)
                logic:loseHp(p, 1, self.skill_name)
                if ai.player:isWounded() then
                  logic:recover { who = ai.player, num = 1, recoverBy = ai.player, skillName = self.skill_name }
                end
              end)
            end
            v = v - 40
            if v > best_v then best, best_v = { { id }, { p } }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best, best_v
  end,
})

return xishu
