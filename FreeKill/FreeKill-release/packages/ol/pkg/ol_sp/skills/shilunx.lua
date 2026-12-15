
local shilunx = fk.CreateSkill {
  name = "shilunx",
}

Fk:loadTranslationTable {
  ["shilunx"] = "世论",
  [":shilunx"] = "出牌阶段限一次，你可以进行“评鉴”并获得对应技能（每回合每个时机限发动一次）。",

  ["#shilunx"] = "世论：进行一次“评鉴”，获得对应技能！",
  ["#shilunx-ask"] = "世论：请评鉴技能",

  ["$shilunx1"] = "君之才学，不过吾口中三五字评耳。",
  ["$shilunx2"] = "月旦雅评，观行辨心，以定一世之论。",
}

local mapper = {
  --出牌阶段
  {
    ex__rende = "纠结之心",
    ex__zhiheng = "年轻有为",
    ol__sanyao = "恃才傲物",
    yanxi = "文明皇后",
    ol_ex__luanwu = "帷幄之至妙",
    shengong = "百炼成钢",
    qingyix = "明皎月影",
    yanru = "黄鹤于飞",
    caifeng = "雅量弘博",
    ty_ex__fencheng = "坼地摧天",
    ol__xinyou = "涓流汇海",
    luanji = "高贵的名门",
    qice = "曹魏的谋主",
    gushe = "螳臂当车",
    xiongluan = "北地枪王",
    ol__shanjia = "虎豹骑首",
    mansi = "花俏蛮娇",
    manwang = "勒格诗惹",
    jianhe = "双剑化龙",
    guangu = "慨然永怀",
    pingduan = "瀚海鲸波",
    xixiang = "一战天下定",
    zhubei = "踌躇的孤雁",
    kuangjuan = "狂才傲世",
    qianfux = "帷幄擎炬",
    mobile__mutao = "坚朴的忠相",
    ol__zhengbing = "利刃风骑",
    renche = "火神的祝佑",
    zuifeng = "雅量之魁英",
  },

  --受到伤害
  {
    ex__fankui = "手眼通天",
    shilu = "狂谋缪算",
    jieming = "驱虎吞狼",
    fangzhu = "霸业继承者",
    ex__jianxiong = "治世之能臣",
    jilei = "恃才放旷",
    huituo = "天资的明君",
    yashi = "仰观太虚",
    liejie = "慧眼识君",
    jianxuan = "魁立倾厦",
    huanghan = "机捷谈笑",
    lixian = "才惠双绝",
    ol_ex__chengxiang = "神通妙算",
    kuangshou = "委蛇两端",
    siqi = "红烛垂泪",
    shisuan = "尔卜尔筮",
  },

  --结束阶段
  {
    mozhi = "金璧之才",
    zhiyan = "微妙玄通",
    ol__biluan = "龙度亭侯",
    zuilun = "魂壮绵竹",
    caiyuan = "景献皇后",
    xingbu = "观星知命",
    miji = "衣褐鲜食",
    biyue = "绝世的舞姬",
    ol__jushou = "固若金汤",
    zhengu = "扣弦的豪将",
    xiangshu = "冠玉啸北",
    lianju = "遐雁归迩",
    ranji = "炎志灼心",
    yichi = "坚争抗壮",
    kudu = "歧路也汤汤",
    fenchao = "烛照官渡",
    ol_ex__zhuiyi = "后后嘉荣",
  },
}

local pingjian_skills = {}
for i = 1, 3 do
  for k, _ in pairs(mapper[i]) do
    table.insert(pingjian_skills, k)
  end
end
shilunx.pingjian_skills = pingjian_skills

Fk:addMiniGame {
  name = shilunx.name,
  qml_path = "packages/ol/qml/ShiLunxBox",
  default_choice = function(player, data)
    return ""
  end,
}

shilunx:addEffect("active", {
  anim_type = "special",
  prompt = "#shilunx",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    --实测线上为4~7个技能
    local skills = room:tableRandomPick(player:getTableMark("shilunx_pool"), room:random(4, 7))
    local strs = {}
    for _, skill in ipairs(skills) do
      for i = 1, 3 do
        if mapper[i][skill] then
          table.insert(strs, mapper[i][skill])
          break
        end
      end
    end
    local data_table = {}
    local charPool = ""
    for _, str in ipairs(room:tableRandomPick(pingjian_skills, 7)) do
      for i = 1, 3 do
        if mapper[i][str] then
          charPool = charPool .. mapper[i][str]
          break
        end
      end
    end
    data_table[player.id] = {
      words = strs,
      charPool = charPool,
    }
    local req = room:askToMiniGame({ player }, {
      skill_name = shilunx.name,
      game_type = shilunx.name,
      data_table = data_table,
      timeout = 30,
    })
    local result = string.split(req:getResult(player), ",")
    local skill, lose = {}, {}
    for _, s in ipairs(skills) do
      for i = 1, 3 do
        if table.contains(result, mapper[i][s]) then
          --四个重置次数的特殊技能
          if table.contains({ "guangu", "qianfux", "kudu", "fenchao" }, s) then
            player:clearSkillHistory(s)
          end
          if not player:hasSkill(s, true) then
            table.insertIfNeed(skill, s)
            room:removeTableMark(player, "shilunx_pool", s)
          else
            table.insertIfNeed(lose, s)
          end
          break
        end
      end
    end
    if #skill > 0 then
      local mark = player:getTableMark(shilunx.name)
      table.insertTableIfNeed(mark, skill)
      room:setPlayerMark(player, shilunx.name, mark)
      room:handleAddLoseSkills(player, skill)
    end
    --当目标有对应技能时，直接触发濯名摸一
    if #lose > 0 then
      for _, s in ipairs(lose) do
        room.logic:trigger(fk.EventLoseSkill, player, { skill = Fk.skills[s], who = player })
      end
    end
  end
})

shilunx:addEffect(fk.SkillEffect, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      table.contains(pingjian_skills, data.skill:getSkeleton().name) and
      table.contains(player:getTableMark(shilunx.name), data.skill:getSkeleton().name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skill = data.skill:getSkeleton().name
    --每个时机每回合限一次，多个出牌阶段也只能发动一个出牌阶段技能
    for i = 1, 3 do
      if mapper[i][skill] then
        room:addTableMark(player, "shilunx_events-turn", i)
        break
      end
    end
    room:removeTableMark(player, shilunx.name, skill)
    room:handleAddLoseSkills(player, "-" .. skill)
    room:addTableMarkIfNeed(player, "shilunx_pool", skill)
  end,
})

shilunx:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    if from:getMark("shilunx_events-turn") ~= 0 then
      local name = skill:getSkeleton().name
      for i = 1, 3 do
        if mapper[i][name] and table.contains(from:getTableMark("shilunx_events-turn"), i) then
          return true
        end
      end
    end
  end,
})

shilunx:addAcquireEffect(function(self, player, is_start, src)
  --每个许劭有自己的池子
  player.room:setPlayerMark(player, "shilunx_pool", pingjian_skills)
end)

return shilunx
