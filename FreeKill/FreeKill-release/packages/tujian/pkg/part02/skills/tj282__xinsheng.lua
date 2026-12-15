-- General: 界左慈 (tj282__jiezuoci) / Skill: 新生 (tj282__xinsheng)
-- adapted from ol/pkg/ol_ex/skills/xinsheng.lua (FreeKill community package, GPL-3.0)
local xinsheng = fk.CreateSkill {
  name = "tj282__xinsheng",
}

Fk:loadTranslationTable {
  ["tj282__xinsheng"] = "新生",
  [":tj282__xinsheng"] = "当你受到1点伤害后，你可以摸一张牌并抽取两张“化身”，一张正面朝上，一张背面朝上，然后你选择并获得一张“化身”。",

  ["#tj282__xinsheng-choice"] = "新生：选择并获得一张“化身”（另一张放回武将牌堆）",
  ["tj282__xinsheng_hidden"] = "背面朝上的武将牌",
}

local U = require("packages.utility.utility")

-- "化身" generals live in the private mark "@[private]&tj282__huashen" (list of general names).
-- Hidden mark "tj282__huashen_declared": names of the huashen a skill has been declared from.
local HUASHEN = "&tj282__huashen"

---@param player ServerPlayer
---@param n integer
---@return string[] @ the generals drawn from the general pile (not yet added)
local function drawHuashen(player, n)
  local room = player.room
  local generals = table.filter(room.general_pile, function (name)
    return Fk.generals[name] ~= nil and #Fk.generals[name]:getSkillNameList() > 0
  end)
  local ret = {}
  for _ = 1, n do
    if #generals == 0 then break end
    local g = table.remove(generals, math.random(#generals))
    table.insert(ret, g)
    table.removeOne(room.general_pile, g)
  end
  return ret
end

---@param player ServerPlayer
---@param names string[]
local function addHuashen(player, names)
  local mark = U.getPrivateMark(player, HUASHEN)
  table.insertTable(mark, names)
  U.setPrivateMark(player, HUASHEN, mark)
end

xinsheng:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xinsheng.name) and target == player
  end,
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, xinsheng.name)
    if player.dead then return end
    local generals = drawHuashen(player, 2)
    if #generals == 0 then return end
    local get = generals[1]
    if #generals == 2 then
      -- generals[1] is face up, generals[2] is face down
      local choice = room:askToChoice(player, {
        choices = { generals[1], "tj282__xinsheng_hidden" },
        skill_name = xinsheng.name,
        prompt = "#tj282__xinsheng-choice",
      })
      if choice == "tj282__xinsheng_hidden" then
        get = generals[2]
      end
      room:returnToGeneralPile({ get == generals[1] and generals[2] or generals[1] })
    end
    addHuashen(player, { get })
  end,
})

-- AI: 摸牌 + 多一张“化身”，总是发动（二选一默认拿正面那张）
xinsheng:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return xinsheng
