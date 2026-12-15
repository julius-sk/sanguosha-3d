-- General: 谋夏侯渊 (tj009__mouxiahouyuan) / Skill: 妙才
-- original
-- 判断（待用户确认）：
--   * ①只有「神速」视为使用的【杀】能真正保密（先按普通【杀】使用，目标决定是否响应后公开，见 tj009__shensu）；
--     其他技能转化的虚拟【杀】在界面上已经显示了种类，仍让目标照常猜。
--   * 每个目标在你「指定目标时」猜一次；公开发生在目标决定是否出【闪】之后（用户 2026-12-13 裁定），
--     公开前此【杀】一直是普通【杀】，公开后按真正的种类生效（实现在 tj009__shensu）。
--     多目标时对每个目标分别保密（用户 2026-12-13 裁定）：某个目标决定完只对它公开，后面的目标被问【闪】时仍不知道种类。
--   * 「本回合连续猜错」：该目标本回合连续两次（及以上）猜错，每多一次连续猜错你摸一张牌；猜对则重新计数。
--   * ②「复原武将牌」＝翻回正面并解除横置；武将牌不需要复原时只能移动装备，两者都不能做时不发动。
local U12 = require "packages.tujian.pkg.part12.p12_util"

local miaocai = fk.CreateSkill {
  name = "tj009__miaocai",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj009__miaocai"] = "妙才",
  [":tj009__miaocai"] = "锁定技，1.当你使用虚拟【杀】指定目标时，不公开【杀】的副类别，目标角色需猜测其副类别并决定是否响应后再公开副类别，若其本回合连续猜错，你摸一张牌。2.你受到伤害后复原你的武将牌或移动场上一张装备牌。",

  ["#tj009__miaocai-guess"] = "妙才：猜测 %src 使用的【杀】是哪一种",
  ["#tj009__miaocai-guesslog"] = "%from 猜测此【杀】为 %arg，%arg2",
  ["tj009__miaocai_right"] = "猜对了",
  ["tj009__miaocai_wrong"] = "猜错了",
  ["tj009__miaocai_reset"] = "复原武将牌",
  ["tj009__miaocai_move"] = "移动场上一张装备牌",
  ["#tj009__miaocai-choice"] = "妙才：复原武将牌，或移动场上一张装备牌",
  ["#tj009__miaocai-move"] = "妙才：移动场上一张装备牌",
}

miaocai:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(miaocai.name) and data.firstTarget and
      data.card.trueName == "slash" and data.card:isVirtual() and #data.card.subcards == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local real = (data.extra_data and data.extra_data.tj009__secret_kind) or data.card.name
    local tos = table.simpleClone(data.use.tos)
    room:sortByAction(tos)
    for _, to in ipairs(tos) do
      if not to.dead and to ~= player then
        local guess = room:askToChoice(to, {
          choices = U12.slashKinds(),
          skill_name = miaocai.name,
          prompt = "#tj009__miaocai-guess:" .. player.id,
        })
        local right = guess == real
        room:sendLog{
          type = "#tj009__miaocai-guesslog",
          from = to.id,
          arg = guess,
          arg2 = right and "tj009__miaocai_right" or "tj009__miaocai_wrong",
        }
        local streak = to:getTableMark("tj009__miaocai_streak-turn")
        local n = streak[tostring(player.id)] or 0
        if right then
          n = 0
        else
          n = n + 1
        end
        streak = table.simpleClone(streak)
        streak[tostring(player.id)] = n
        room:setPlayerMark(to, "tj009__miaocai_streak-turn", streak)
        if n >= 2 and not player.dead then
          player:drawCards(1, miaocai.name)
        end
      end
    end
  end,
})

local function needReset(player)
  return not player.faceup or player.chained
end

miaocai:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(miaocai.name) and
      (needReset(player) or #player.room:canMoveCardInBoard("e") > 0)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    if needReset(player) then table.insert(choices, "tj009__miaocai_reset") end
    if #room:canMoveCardInBoard("e") > 0 then table.insert(choices, "tj009__miaocai_move") end
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = miaocai.name,
      prompt = "#tj009__miaocai-choice",
    })
    if choice == "tj009__miaocai_reset" then
      if not player.faceup then player:turnOver() end
      if player.chained and not player.dead then player:setChainState(false) end
    else
      local tos = room:askToChooseToMoveCardInBoard(player, {
        flag = "e",
        skill_name = miaocai.name,
        prompt = "#tj009__miaocai-move",
        cancelable = false,
      })
      if #tos == 2 then
        room:askToMoveCardInBoard(player, {
          target_one = tos[1],
          target_two = tos[2],
          skill_name = miaocai.name,
          flag = "e",
        })
      end
    end
  end,
})

-- AI：猜种类时随机猜（默认总猜第一项「普通【杀】」，很好猜错）
miaocai:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if (ai.data[6] or ""):startsWith("#tj009__miaocai-choice") then return { ai.data[1][1] }, 1 end -- 能复原就复原
    return { table.random(ai.data[1]) }, 1
  end,
})

return miaocai
