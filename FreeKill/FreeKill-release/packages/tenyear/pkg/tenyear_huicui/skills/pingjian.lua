
local pingjian = fk.CreateSkill {
  name = "ty__pingjian",
}

local pingjian_skills = {
  ["play"] = {
    "qiangwu", "qiangxi", "luanji", "ty_ex__sanyao", "ol__xuehen", "ty__fenyue",
    "ex__yijue", "daoshu", "ty_ex__xianzhen", "tianyi", "zhanjue", "mansi",
    "ty__lianji", "ty_ex__wurong", "lianhuan", "jiuchi", "zenhui", "duwu", "xuezhao",
    "kurou", "jianyan", "ty_ex__mieji", "ex__zhiheng", "ex__guose", "ty_ex__shenxing",
    "ty__songci", "guolun", "duliang", "gongxin", "lueming", "jijie",
    "busuan", "minsi", "ty__lianzhu", "ex__fanjian", "tanbei", "ty__qingcheng",
    "jinhui", "chengshang", "weimeng", "ty__songshu", "poxi", "ty_ex__ganlu",
    "qixi", "ty__kuangfu", "qice", "ty_ex__gongqi", "ty_ex__huaiyi", "dingpan",
    "shanxi", "cuijian", "tiaoxin", "qingnang", "quji", "ty_ex__anguo",
    "limu", "ex__jieyin", "ty_ex__anxu", "ty_ex__mingce", "ziyuan", "lijian",
    "mingjian", "ex__rende", "mizhao", "yanjiao", "dimeng", "zhijian",
    "quhu", "tunan", "nuchen", "kanji", "m_ex__duanliang", "huoji", "feijun",
    "ty_ex__pindi", "chaofeng", "yingshui", "qiongying", "zigu", "weiwu",
    "chiying", "huahuo", "liangxiu", "shuojian", "zongshiy", "fulil",
    "liangyan", "kuizhen", "ty__xiongsuan", "lvxin", "huiji", "ty__beini",
    "jichun", "changqu", "jiuxianc", "wencan", "qiangzhiz", "ty__jianji",
    "jianguo", "ty__wuyuan", "jianzheng", "wuyanc", "wuwei", "zuojun",
    "sirui", "quzhou",
    "wanchan", "xianju", "zhonge", "fujue", "jiesi", "zijue", "herong", "beiyu", "dianlun", "hangzhu", "liexiang",
    "ty__qimei", "jilie", "dulu", "rencheng", "xiaowul", "zouyi", "xixing", "juao", "zhanban", "ty__zhongtao", "juxi",
  },
  ["phase_start"] = {
    "junbing", "ty_ex__zhiyan", "ty__tunjiang", "ex__biyue", "ty_ex__jingce", "ty__zhenxing",
    "mozhi", "zuilun", "fujian", "kunfen", "ol__jushou", "zhengu",
    "ty_ex__bingyi", "miji",  "juece", "huimin", "sp__youdi", "ty__kuanshi",
    "ty__jieying", "suizheng", "ty_ex__zhenjun", "jujian", "daiyan", "nuanhui",
    "ty__qinqing", "yuanhu", "ty__shengxi", "chenyong", "xunjie", "ty__shuliang",
    "zhuanwen", "zhiwang",
  },
  ["damaged"] = {
    "ty_ex__yaoming", "danxin", "ol__guixin", "ty__benyu", "ex__fankui", "ex__ganglie",
    "ex__yiji", "ex__jianxiong", "ty_ex__enyuan", "jijing", "chouce", "jieming",
    "fangzhu", "jiushi", "ty_ex__chengxiang", "huituo", "ty__wangxi", "yuce",
    "zhichi", "ty_ex__zhiyu", "yachai", "wanggui", "qianlong", "dingcuo",
    "peiqi", "ty__hengjiang", "jini", "fumou", "kangli",
    "xianniang", "zhantao", "yizhen",
  },
}

pingjian.pingjian_skills = pingjian_skills

Fk:loadTranslationTable{
  ["ty__pingjian"] = "评荐",
  [":ty__pingjian"] = "出牌阶段，或结束阶段，或当你受到伤害后，你可以从对应时机的技能池中随机抽取三个技能，选择并发动其中一个"..
  "（每个技能限发动一次）。",

  ["#ty__pingjian"] = "评荐：从三个出牌阶段的技能中选择一个学习",
  ["#ty__pingjian-choice"] = "评荐：选择要学习的技能",

  ["$ty__pingjian1"] = "识人读心，评荐推达。",
  ["$ty__pingjian2"] = "月旦雅评，试论天下。",
}

local function getPingjianSkills(player, event)
  return table.filter(pingjian_skills[event], function (skill_name)
    return Fk.skills[skill_name] and not player:hasSkill(skill_name, true) and
      not table.contains(player:getTableMark("ty__pingjian_used_skills"), skill_name)
  end)
end

pingjian:addEffect("active", {
  prompt = "#ty__pingjian",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local skills = getPingjianSkills(player, "play")
    if #skills == 0 then return false end
    local choices = room:tableRandomPick(skills, 3)
    local skill_name = room:askToChoice(player, {
      choices = choices,
      skill_name = pingjian.name,
      prompt = "#ty__pingjian-choice",
      detailed = true,
    })
    room:addTableMark(player, "ty__pingjian_used_skills", skill_name)
    local phase_event = room.logic:getCurrentEvent():findParent(GameEvent.Phase)
    if player:hasSkill(skill_name) or not phase_event then
      return false
    end

    room:handleAddLoseSkills(player, skill_name)
    room:addTableMark(player, "pingjian_play_skill-phase", skill_name)
    phase_event:addCleaner(function()
      room:handleAddLoseSkills(player, "-" .. skill_name)
    end)
  end,
})

pingjian:addEffect(fk.SkillEffect, {
  is_delay_effect = true,
  priority = 2,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("pingjian_play_skill-phase"), data.skill.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skillName = data.skill.name
    room:removeTableMark(player, "pingjian_play_skill-phase", skillName)
    room:handleAddLoseSkills(player, "-" .. skillName)
  end,
})

pingjian:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingjian.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = getPingjianSkills(player, "damaged")
    if #skills == 0 then return false end
    local choices = room:tableRandomPick(skills, 3)
    local skill_name = room:askToChoice(player, {
      choices = choices,
      skill_name = pingjian.name,
      prompt = "#ty__pingjian-choice",
      detailed = true,
    })
    room:addTableMark(player, "ty__pingjian_used_skills", skill_name)
    room:handleAddLoseSkills(player, skill_name)
    local skel = Fk.skill_skels[skill_name]
    for _, skill in ipairs(skel.effects) do
      if skill:isInstanceOf(TriggerSkill) and skill.event == fk.Damaged and skill:triggerable(event, target, player, data) then
        skill:trigger(event, target, player, data)
      end
    end
    room:handleAddLoseSkills(player, "-"..skill_name)
  end,
})

pingjian:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pingjian.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = getPingjianSkills(player, "phase_start")
    if #skills == 0 then return false end
    local choices = room:tableRandomPick(skills, 3)
    local skill_name = room:askToChoice(player, {
      choices = choices,
      skill_name = pingjian.name,
      prompt = "#ty__pingjian-choice",
      detailed = true,
    })
    room:addTableMark(player, "ty__pingjian_used_skills", skill_name)
    room:handleAddLoseSkills(player, skill_name)
    local skel = Fk.skill_skels[skill_name]
    for _, skill in ipairs(skel.effects) do
      if skill:isInstanceOf(TriggerSkill) and skill.event == fk.EventPhaseStart and skill:triggerable(event, target, player, data) then
        skill:trigger(event, target, player, data)
      end
    end
    room:handleAddLoseSkills(player, "-"..skill_name)
  end,
})

pingjian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    return { {} }, 500
  end,
})

pingjian:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return pingjian
