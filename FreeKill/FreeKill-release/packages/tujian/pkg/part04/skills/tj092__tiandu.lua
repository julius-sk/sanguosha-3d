-- General: tj092__jieguojia (界郭嘉)  Skill: 天妒
-- 原创（与标准版〖天妒〗同名：标准版是获得判定牌，这里是使用判定牌）。
-- 「类判定牌」按判定牌理解：任意角色的判定牌生效后（即将进入弃牌堆时），你可以立即使用它；
-- 若这是你自己的判定，且这张牌是基本牌或普通锦囊牌，你可以令它额外结算一次。

local tiandu = fk.CreateSkill {
  name = "tj092__tiandu",
}

Fk:loadTranslationTable{
  ["tj092__tiandu"] = "天妒",
  [":tj092__tiandu"] = "当任意角色的判定牌生效后进入弃牌堆时，你可以立即使用之。若为你的判定牌，你可令其结算两次。",

  ["#tj092__tiandu-use"] = "天妒：你可以使用判定牌%arg",
  ["#tj092__tiandu-twice"] = "天妒：是否令%arg结算两次？",
}

tiandu:addEffect(fk.FinishJudge, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not (player:hasSkill(tiandu.name) and data.card) then return false end
    local id = data.card:getEffectiveId()
    return id ~= nil and player.room:getCardArea(id) == Card.Processing
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local id = data.card:getEffectiveId()
    local use = room:askToUseRealCard(player, {
      pattern = { id },
      expand_pile = { id },
      skill_name = tiandu.name,
      prompt = "#tj092__tiandu-use:::" .. Fk:getCardById(id):toLogString(),
      cancelable = true,
      skip = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
    if use then
      event:setCostData(self, { use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).use
    local card = use.card
    if target == player and (card.type == Card.TypeBasic or card:isCommonTrick()) and
      room:askToSkillInvoke(player, {
        skill_name = tiandu.name,
        prompt = "#tj092__tiandu-twice:::" .. card:toLogString(),
      }) then
      use.additionalEffect = (use.additionalEffect or 0) + 1
    end
    room:useCard(use)
  end,
})

-- AI：自己的判定牌是基本牌/普通锦囊时总是结算两次（是否使用判定牌交给引擎默认）
tiandu:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tiandu
