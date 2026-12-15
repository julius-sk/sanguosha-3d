-- generals of part04 (generated from the worklist; skills live in ./skills)
return function(extension)
  local g
  g = General:new(extension, "tj100__jiezhangfei", "shu", 5, 5)
  g:addSkills{ "tj100__paoxiao", "tj100__tishen" }
  g = General:new(extension, "tj354__yuanyin", "qun", 3, 3)
  g:addSkills{ "tj354__moshou", "tj354__yunjiu" }
  g = General:new(extension, "tj071__caofang", "wei", 4, 4)
  g:addSkills{ "tj071__zhimin", "tj071__guidi" }
  g = General:new(extension, "tj174__pangfengyi", "shu", 3, 3, General.Female)
  g:addSkills{ "tj174__yitong", "tj174__peiniang" }
  g = General:new(extension, "tj331__moucaoxing", "qun", 4, 4)
  g:addSkills{ "tj331__liushi", "tj331__anxian" }
  g = General:new(extension, "tj189__jiehuanggai", "wu", 4, 4)
  g:addSkills{ "tj189__kurou", "tj189__zhaxiang" }
  g = General:new(extension, "tj064__dufuren", "wei", 4, 4, General.Female)
  g:addSkills{ "tj064__yise", "tj064__shunshi" }
  g = General:new(extension, "tj206__jiezhangzhaozhanghong", "wu", 3, 3)
  g:addSkills{ "tj206__zhijian", "tj206__guzheng" }
  g = General:new(extension, "tj296__weigongsunzan", "qun", 4, 4)
  g:addSkills{ "tj296__juxi", "tj296__zhuitao" }
  g = General:new(extension, "tj145__mayunlu", "shu", 4, 4, General.Female)
  g:addSkills{ "tj145__fengpo", "tj145__huanjun" }
  g = General:new(extension, "tj285__lecaiwenji", "qun", 3, 3, General.Female)
  g:addSkills{ "tj285__shuangjia", "tj285__beifen" }
  g = General:new(extension, "tj221__guyong", "wu", 3, 3)
  g:addSkills{ "tj221__shenxing", "tj221__jucai" }
  g = General:new(extension, "tj019__moulejin", "wei", 4, 4)
  g:addSkills{ "tj019__xiaoguo", "tj019__xieyu" }
  g = General:new(extension, "tj156__zuwuxian", "shu", 3, 3, General.Female)
  g:addSkills{ "tj156__yirong", "tj156__guixiang", "tj156__muyin" }
  g = General:new(extension, "tj241__mouliuzan", "wu", 4, 4)
  g:addSkills{ "tj241__fenyin", "tj241__liji" }
  g = General:new(extension, "tj197__wuluxun", "wu", 3, 3)
  g:addSkills{ "tj197__xiongmu", "tj197__zhangcai", "tj197__ruxian" }
  g = General:new(extension, "tj202__lexiaoqiao", "wu", 4, 4, General.Female)
  g:addSkills{ "tj202__qiqin", "tj202__weiwan" }
  g = General:new(extension, "tj021__moucaohong", "wei", 4, 4)
  g:addSkills{ "tj021__yingjia", "tj021__tanbao" }
  g = General:new(extension, "tj024__moucaozhi", "wei", 4, 4)
  g:addSkills{ "tj024__luoying", "tj024__jiushi", "tj024__chengzhang" }
  g = General:new(extension, "tj149__dongyun", "shu", 3, 3)
  g:addSkills{ "tj149__bingzheng", "tj149__sheyan", "tj149__fuguo" }
  g = General:new(extension, "tj353__zhugejing", "qun", 4, 4)
  g:addSkills{ "tj353__yanzuo", "tj353__zuyin", "tj353__pijian" }
  g = General:new(extension, "tj253__zhangyao", "wu", 4, 4, General.Female)
  g:addSkills{ "tj253__yuanyu", "tj253__xiyan" }
  g = General:new(extension, "tj028__mouwangyi", "wei", 4, 4, General.Female)
  g:addSkills{ "tj028__zhenlie", "tj028__miji" }
  g = General:new(extension, "tj081__shiguoyuan", "wei", 3, 3)
  g:addSkills{ "tj081__qingdao", "tj081__xiugeng", "tj081__chenshe" }
  g = General:new(extension, "tj322__jieliuyan", "qun", 3, 3)
  g:addSkills{ "tj322__limu", "tj322__tushe", "tj322__tongjue" }
  g = General:new(extension, "tj105__moumachao", "shu", 4, 4)
  g:addSkills{ "tj105__mashen", "tj105__gangqi", "tj105__xunchi" }
  g = General:new(extension, "tj092__jieguojia", "wei", 3, 3)
  g:addSkills{ "tj092__dingce", "tj092__yiji", "tj092__tiandu", "tj092__baichu" }
  g = General:new(extension, "tj073__zuzhongyu", "wei", 3, 3)
  g:addSkills{ "tj073__zhidui", "tj073__jiesi", "tj073__baozu" }

  Fk:loadTranslationTable{
    ["tj100__jiezhangfei"] = "界张飞",
    ["#tj100__jiezhangfei"] = "明良千古",
    ["designer:tj100__jiezhangfei"] = "图鉴",
    ["tj354__yuanyin"] = "袁胤",
    ["#tj354__yuanyin"] = "仲氏孤忠",
    ["designer:tj354__yuanyin"] = "图鉴",
    ["tj071__caofang"] = "曹芳",
    ["#tj071__caofang"] = "迷瞑终觉",
    ["designer:tj071__caofang"] = "图鉴",
    ["tj174__pangfengyi"] = "庞凤衣",
    ["#tj174__pangfengyi"] = "瞳悉万机",
    ["designer:tj174__pangfengyi"] = "图鉴",
    ["tj331__moucaoxing"] = "谋曹性",
    ["#tj331__moucaoxing"] = "横马张弓",
    ["designer:tj331__moucaoxing"] = "图鉴",
    ["tj189__jiehuanggai"] = "界黄盖",
    ["#tj189__jiehuanggai"] = "炙链困敌",
    ["designer:tj189__jiehuanggai"] = "图鉴",
    ["tj064__dufuren"] = "杜夫人",
    ["#tj064__dufuren"] = "沛王太妃",
    ["designer:tj064__dufuren"] = "图鉴",
    ["tj206__jiezhangzhaozhanghong"] = "界张昭&张纮",
    ["#tj206__jiezhangzhaozhanghong"] = "锦运绵长",
    ["designer:tj206__jiezhangzhaozhanghong"] = "图鉴",
    ["tj296__weigongsunzan"] = "威公孙瓒",
    ["#tj296__weigongsunzan"] = "武勇戾猛",
    ["designer:tj296__weigongsunzan"] = "图鉴",
    ["tj145__mayunlu"] = "马云騄",
    ["#tj145__mayunlu"] = "花海舞枪",
    ["designer:tj145__mayunlu"] = "图鉴",
    ["tj285__lecaiwenji"] = "乐蔡文姬",
    ["#tj285__lecaiwenji"] = "胡笳十八拍",
    ["designer:tj285__lecaiwenji"] = "图鉴",
    ["tj221__guyong"] = "顾雍",
    ["#tj221__guyong"] = "随能所任",
    ["designer:tj221__guyong"] = "图鉴",
    ["tj019__moulejin"] = "谋乐进",
    ["#tj019__moulejin"] = "凯歌高旋",
    ["designer:tj019__moulejin"] = "图鉴",
    ["tj156__zuwuxian"] = "族吴苋",
    ["#tj156__zuwuxian"] = "金玉满堂",
    ["designer:tj156__zuwuxian"] = "图鉴",
    ["tj241__mouliuzan"] = "谋留赞",
    ["#tj241__mouliuzan"] = "高歌陷陈",
    ["designer:tj241__mouliuzan"] = "图鉴",
    ["tj197__wuluxun"] = "武陆逊",
    ["#tj197__wuluxun"] = "释武怀儒",
    ["designer:tj197__wuluxun"] = "图鉴",
    ["tj202__lexiaoqiao"] = "乐小乔",
    ["#tj202__lexiaoqiao"] = "绿绮嫒媛",
    ["designer:tj202__lexiaoqiao"] = "图鉴",
    ["tj021__moucaohong"] = "谋曹洪",
    ["#tj021__moucaohong"] = "洪天巨擘",
    ["designer:tj021__moucaohong"] = "图鉴",
    ["tj024__moucaozhi"] = "谋曹植",
    ["#tj024__moucaozhi"] = "七步绝章",
    ["designer:tj024__moucaozhi"] = "图鉴",
    ["tj149__dongyun"] = "董允",
    ["#tj149__dongyun"] = "忠驱虎狼",
    ["designer:tj149__dongyun"] = "图鉴",
    ["tj353__zhugejing"] = "诸葛京",
    ["#tj353__zhugejing"] = "清芦剑影",
    ["designer:tj353__zhugejing"] = "图鉴",
    ["tj253__zhangyao"] = "张媱",
    ["#tj253__zhangyao"] = "双姝绰约",
    ["designer:tj253__zhangyao"] = "图鉴",
    ["tj028__mouwangyi"] = "谋王异",
    ["#tj028__mouwangyi"] = "倾天泻雨",
    ["designer:tj028__mouwangyi"] = "图鉴",
    ["tj081__shiguoyuan"] = "势国渊",
    ["#tj081__shiguoyuan"] = "清介有守",
    ["designer:tj081__shiguoyuan"] = "图鉴",
    ["tj322__jieliuyan"] = "界刘焉",
    ["#tj322__jieliuyan"] = "秋霜金枫",
    ["designer:tj322__jieliuyan"] = "图鉴",
    ["tj105__moumachao"] = "谋马超",
    ["#tj105__moumachao"] = "武动乾坤",
    ["designer:tj105__moumachao"] = "图鉴",
    ["tj092__jieguojia"] = "界郭嘉",
    ["#tj092__jieguojia"] = "一世风华",
    ["designer:tj092__jieguojia"] = "图鉴",
    ["tj073__zuzhongyu"] = "族钟毓",
    ["#tj073__zuzhongyu"] = "智辩捷才",
    ["designer:tj073__zuzhongyu"] = "图鉴",
  }
  do
    local g = General:new(extension, "tj112__jieliuchan", "shu", 4, 4)
    g:addSkills { "tj112__xiangle", "tj112__fangquan", "tj112__ruoyu" }
    Fk:loadTranslationTable{
      ["tj112__jieliuchan"] = "界刘禅",
      ["#tj112__jieliuchan"] = "虚拟天团",
      ["designer:tj112__jieliuchan"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj216__mouchengpu", "wu", 4, 4)
    g:addSkills { "tj216__lihuo", "tj216__chunlao" }
    Fk:loadTranslationTable{
      ["tj216__mouchengpu"] = "谋程普",
      ["#tj216__mouchengpu"] = "厉火燃战",
      ["designer:tj216__mouchengpu"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj011__jiexuhuang", "wei", 4, 4)
    g:addSkills { "tj011__duanliang", "tj011__jiezi" }
    Fk:loadTranslationTable{
      ["tj011__jiexuhuang"] = "界徐晃",
      ["#tj011__jiexuhuang"] = "挥器扫敌",
      ["designer:tj011__jiexuhuang"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj053__jianggan", "wei", 3, 3)
    g:addSkills { "tj053__mingfang", "tj053__duibian", "tj053__jibian" }
    Fk:loadTranslationTable{
      ["tj053__jianggan"] = "蒋干",
      ["#tj053__jianggan"] = "千帆征战",
      ["designer:tj053__jianggan"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj094__mouliubei", "shu", 4, 4)
    g:addSkills { "tj094__rende", "tj094__tuotu", "tj094__zhangwu", "tj094__jijiang" }
    Fk:loadTranslationTable{
      ["tj094__mouliubei"] = "谋刘备",
      ["#tj094__mouliubei"] = "六星耀帝",
      ["designer:tj094__mouliubei"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj077__hanlong", "wei", 4, 4)
    g:addSkills { "tj077__qianxing", "tj077__cibei" }
    Fk:loadTranslationTable{
      ["tj077__hanlong"] = "韩龙",
      ["#tj077__hanlong"] = "白虹贯日",
      ["designer:tj077__hanlong"] = "图鉴",
    }
  end
  do
    local g = General:new(extension, "tj184__mouganning", "wu", 4, 7)
    g:addSkills { "tj184__jieying", "tj184__jinlong", "tj184__jinling" }
    Fk:loadTranslationTable{
      ["tj184__mouganning"] = "谋甘宁",
      ["#tj184__mouganning"] = "战破无间",
      ["designer:tj184__mouganning"] = "图鉴",
    }
  end
end
