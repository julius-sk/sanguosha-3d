-- General: tj168__zhaozhi (赵直)  Skill: tj168__tongguan (统观)
-- adapted from tenyear/tenyear_huicui/skills/tongguan.lua
local tongguan = fk.CreateSkill {
  name = "tj168__tongguan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj168__tongguan"] = "统观",
  [":tj168__tongguan"] = "锁定技，每名角色的回合开始时，你为其选择一项属性（每种属性最多选三次）：1.武勇，造成伤害；2.刚硬，回复体力或手牌数大于体力值；3.多谋，非摸牌阶段摸牌；4.果决，弃置或获得其他角色的牌；5.仁智，交给其他角色牌。",

  ["tg_wuyong"] = "武勇",
  [":tg_wuyong"] = "回合结束时，若其本回合造成过伤害，你对一名其他角色造成1点伤害",
  ["tg_gangying"] = "刚硬",
  [":tg_gangying"] = "回合结束时，若其手牌数大于体力值，或其本回合回复过体力，你选择一名角色，令其回复1点体力",
  ["tg_duomou"] = "多谋",
  [":tg_duomou"] = "回合结束时，若其本回合摸牌阶段外摸过牌，你摸两张牌",
  ["tg_guojue"] = "果决",
  [":tg_guojue"] = "回合结束时，若其本回合弃置或获得过其他角色的牌，你弃置一名其他角色区域内的至多两张牌",
  ["tg_renzhi"] = "仁智",
  [":tg_renzhi"] = "回合结束时，若其本回合交给其他角色牌，你令一名其他角色将手牌摸至体力上限（至多摸五张）",

  ["#tj168__tongguan-choice"] = "统观：为 %dest 选择一项属性（每种属性至多被选择三次）",
  ["@[private]:tj168__tongguan"] = "统观",

}

local U = require "packages.utility.utility"

local tg_list = { "tg_wuyong", "tg_gangying", "tg_duomou", "tg_guojue", "tg_renzhi" }

tongguan:addEffect(fk.TurnStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tongguan.name) and not target.dead then
      local record = player.room:getBanner("tj168__tongguan_record") or {3, 3, 3, 3, 3}
      return table.find(record, function(n) return n > 0 end) ~= nil
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, {tos = {target}})
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local record = room:getBanner("tj168__tongguan_record") or {3, 3, 3, 3, 3}
    local choices = {}
    for i = 1, 5 do
      if record[i] > 0 then
        table.insert(choices, tg_list[i])
      end
    end
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tongguan.name,
      prompt = "#tj168__tongguan-choice::" .. target.id,
      detailed = true,
    })
    if not choice or choice == "" then choice = choices[1] end
    room:setPlayerMark(target, "tj168__tongguan_info", choice)
    local i = table.indexOf(tg_list, choice)
    record[i] = record[i] - 1
    room:setBanner("tj168__tongguan_record", record)
    U.setPrivateMark(target, ":tj168__tongguan", choice, {player.id})
  end,
})

-- AI: every reward is ours, so give each player the attribute they are most likely to fulfil this turn
-- (hand > hp -> 刚硬; otherwise 武勇 for an attacker, 多谋/果决 as fallbacks)
tongguan:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local id = tonumber((ai.data[6] or ""):split(":")[3] or "")
    local p = id and ai.room:getPlayerById(id)
    local order = { "tg_wuyong", "tg_gangying", "tg_guojue", "tg_duomou", "tg_renzhi" }
    if p and p:getHandcardNum() > p.hp + 1 then
      order = { "tg_gangying", "tg_wuyong", "tg_guojue", "tg_duomou", "tg_renzhi" }
    end
    for _, c in ipairs(order) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return tongguan
