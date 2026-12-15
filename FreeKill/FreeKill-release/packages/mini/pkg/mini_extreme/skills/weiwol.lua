local weiwol = fk.CreateSkill {
  name = "mini__weiwol",
  max_branches_use_time = {
    ["mini__weiwol_damage"] = {
      [Player.HistoryPhase] = 1,
    },
    ["mini__weiwol_discard"] = {
      [Player.HistoryPhase] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["mini__weiwol"] = "帷幄",
  [":mini__weiwol"] = "出牌阶段各限一次，你可以：1.对一名手牌数大于X的角色造成1点伤害；2.与一名手牌数小于X的角色各弃置一张牌"..
  "（X为你的谋略值，至少为1）。然后你获得2点<a href='mini_moulue'>谋略值</a>。",

  ["#mini__weiwol"] = "帷幄：你可选择一项执行",
  ["mini__weiwol_damage"] = "对一名手牌数大于%arg的角色造成1点伤害",
  ["mini__weiwol_discard"] = "与一名手牌数小于%arg的角色各弃置一张牌",

  ["$mini__weiwol1"] = "且凭书生意气，指点万里舆图。",
  ["$mini__weiwol2"] = "挥麈扬策，筹无不中。",
}

---@type miniUtil
local miniUtil = require "packages.mini.mini_util"

weiwol:addEffect("active", {
  prompt = "#mini__weiwol",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local choices = {}
    local num = math.max(1, player:getMark(miniUtil.MoulueMark))
    if weiwol:withinBranchTimesLimit(player, "mini__weiwol_damage", Player.HistoryPhase) then
      table.insert(choices, "mini__weiwol_damage:::" .. num)
    end
    if weiwol:withinBranchTimesLimit(player, "mini__weiwol_discard", Player.HistoryPhase) then
      table.insert(choices, "mini__weiwol_discard:::" .. num)
    end

    return UI.ComboBox { choices = choices, all_choices = { "mini__weiwol_damage:::" .. num, "mini__weiwol_discard:::" .. num } }
  end,
  can_use = function(self, player)
    return
      weiwol:withinBranchTimesLimit(player, "mini__weiwoll_damage", Player.HistoryPhase) or
      weiwol:withinBranchTimesLimit(player, "mini__weiwol_discard", Player.HistoryPhase)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected ~= 0 or self.interaction.data == nil then
      return false
    end

    if self.interaction.data:startsWith("mini__weiwol_damage") then
      return to_select:getHandcardNum() > math.max(1, player:getMark(miniUtil.MoulueMark))
    else
      return to_select:getHandcardNum() < math.max(1, player:getMark(miniUtil.MoulueMark))
    end
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = weiwol.name
    local from = effect.from
    local to = effect.tos[1]

    local dataSplited = self.interaction.data:split(":::")
    from:addSkillBranchUseHistory(skillName, dataSplited[1])

    if dataSplited[1] == "mini__weiwol_damage" then
      room:damage{
        from = from,
        to = to,
        damage = 1,
        skillName = skillName,
      }
    else
      for _, p in ipairs({ from, to }) do
        if p:isAlive() and not p:isNude() then
          room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = skillName,
            cancelable = false,
          })
        end
      end
    end

    miniUtil.handleMoulue(from, 2)
  end,
})

return weiwol
