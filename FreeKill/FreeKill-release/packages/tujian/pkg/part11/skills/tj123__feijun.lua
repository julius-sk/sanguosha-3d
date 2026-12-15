-- General: 军王平 (tj123__junwangping) / Skill: 飞军 (tj123__feijun)  -- original
local S = require "packages.tujian.pkg.summon_util"

local feijun = fk.CreateSkill {
  name = "tj123__feijun",
}

Fk:loadTranslationTable{
  ["tj123__feijun"] = "飞军",
  [":tj123__feijun"] = "召唤技，游戏开始时，你在你的上家或下家召唤1个“无当飞军”单位，体力4，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“无当飞军”单位拥有技能“山隐”。",
  ["#tj123__feijun-choice"] = "飞军：在你的上家还是下家召唤“无当飞军”？",
  ["tj123__feijun_last"] = "上家",
  ["tj123__feijun_next"] = "下家",
}

S.summoners[feijun.name] = function(player)
  local room = player.room
  local choice = room:askToChoice(player, {
    choices = { "tj123__feijun_next", "tj123__feijun_last" },
    skill_name = feijun.name,
    prompt = "#tj123__feijun-choice",
  })
  local opts = { hp = 4, maxHp = 4 }
  if choice == "tj123__feijun_last" then opts.before = player else opts.after = player end
  local unit = S.summon(player, "tj123__wudangfeijun", opts)
  if not unit then S.fullLog(player) end
  return unit
end

feijun:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(feijun.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, feijun.name)
  end,
})

return feijun
