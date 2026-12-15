-- tujian part11: 召唤技武将（10 个）及其召唤单位。Returns a function(extension).
-- 召唤单位是隐藏武将（hidden），不会出现在选将框里；体力、护甲在召唤时按技能描述设置。
-- 公共机制见 pkg/summon_util.lua 和 pkg/cards/skills/tj_summon_rule.lua。
return function(extension)
  local function general(name, kingdom, hp, skills)
    local g = General:new(extension, name, kingdom, hp, hp)
    g:addSkills(skills)
    return g
  end
  local function unit(name, kingdom, hp, skills, cn)
    local g = General:new(extension, name, kingdom, hp, hp)
    g.total_hidden = true
    g:addSkills(skills)
    Fk:loadTranslationTable{ [name] = cn }
    return g
  end

  general("tj044__juncaochun", "wei", 4, { "tj044__tuqi", "tj044__shanjia" }):addRelatedSkills { "tj044__chongfeng" }
  unit("tj044__hubaoqi", "wei", 1, { "tj044__chongfeng" }, "虎豹骑")

  general("tj123__junwangping", "shu", 4, { "tj123__feijun", "tj123__binglve", "tj123__qianshe" }):addRelatedSkills { "tj123__shanyin" }
  unit("tj123__wudangfeijun", "shu", 4, { "tj123__shanyin" }, "无当飞军")

  general("tj159__junchendao", "shu", 4, { "tj159__wanglie", "tj159__baier" }):addRelatedSkills { "tj159__anhu" }
  unit("tj159__baierbing", "shu", 4, { "tj159__anhu" }, "白毦兵")

  general("tj217__junhandang", "wu", 4, { "tj217__gongqi", "tj217__jiefan" }):addRelatedSkills { "tj217__fanjie" }
  unit("tj217__jiefanwei", "wu", 3, { "tj217__fanjie" }, "解烦卫")

  general("tj292__junlijueguosi", "qun", 5, { "tj292__langxi", "tj292__tanbei", "tj292__feixiong" })
    :addRelatedSkills { "tj292__youyong", "tj292__naochu", "tj292__yineng" }
  unit("tj292__feixiongjun", "qun", 4, { "tj292__youyong", "tj292__naochu", "tj292__yineng" }, "飞熊军")

  general("tj295__jungongsunzan", "qun", 4, { "tj295__baiju", "tj295__qiaomeng" })
    :addRelatedSkills { "tj295__yicong", "tj295__fengxu", "tj295__zhulu" }
  unit("tj295__baima_zhulu", "qun", 4, { "tj295__yicong", "tj295__zhulu" }, "白马义从")
  unit("tj295__baima_fengxu", "qun", 4, { "tj295__yicong", "tj295__fengxu" }, "白马义从")

  general("tj298__jungaoshun", "qun", 4, { "tj298__poying", "tj298__xianzhen", "tj298__jinjiu" }):addRelatedSkills { "tj298__zheji" }
  unit("tj298__xianzhenying", "qun", 3, { "tj298__zheji" }, "陷阵营")

  general("tj309__junzhangbao", "qun", 4, { "tj309__yingbing", "tj309__zhoufu" })
  unit("tj309__yingbing_unit", "qun", 4, {}, "影兵")

  general("tj310__junwutugu", "qun", 15, { "tj310__ranshang", "tj310__hanyong", "tj310__manbing" }):addRelatedSkills { "tj310__manyong" }
  unit("tj310__tengjiabing", "qun", 2, { "tj310__manyong" }, "藤甲兵")

  general("tj314__junquyi", "qun", 4, { "tj314__xiandeng", "tj314__fuqi", "tj314__jiaozi" }):addRelatedSkills { "tj314__zheti" }
  unit("tj314__xiandengsishi", "qun", 2, { "tj314__zheti" }, "先登死士")

  Fk:loadTranslationTable{
    ["tj044__juncaochun"] = "军曹纯", ["#tj044__juncaochun"] = "虎啸龙渊",
    ["tj123__junwangping"] = "军王平", ["#tj123__junwangping"] = "镇北柱国",
    ["tj159__junchendao"] = "军陈到", ["#tj159__junchendao"] = "忠勇敢战",
    ["tj217__junhandang"] = "军韩当", ["#tj217__junhandang"] = "箭厉沙场",
    ["tj292__junlijueguosi"] = "军李傕郭汜", ["#tj292__junlijueguosi"] = "红芒煞日",
    ["tj295__jungongsunzan"] = "军公孙瓒", ["#tj295__jungongsunzan"] = "弯弓逐苍",
    ["tj298__jungaoshun"] = "军高顺", ["#tj298__jungaoshun"] = "九州山河",
    ["tj309__junzhangbao"] = "军张宝", ["#tj309__junzhangbao"] = "神符咒术",
    ["tj310__junwutugu"] = "军兀突骨", ["#tj310__junwutugu"] = "势如山崩",
    ["tj314__junquyi"] = "军麹义", ["#tj314__junquyi"] = "虎贲冠勇",
  }
end
