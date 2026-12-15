-- generals of part08 (generated from the worklist; skills live in ./skills)
local U = require "packages.utility.utility"

return function(extension)
  local g
  g = General:new(extension, "tj171__chenshi", "shu", 4, 4)
  g:addSkills{ "tj171__qingbei", "tj171__suizhan" }
  g = General:new(extension, "tj133__mouzhangsong", "shu", 3, 3)
  g:addSkills{ "tj133__xiantu", "tj133__qiangshi" }
  g = General:new(extension, "tj164__liuba", "shu", 3, 3)
  g:addSkills{ "tj164__zhubi", "tj164__liuzhuan" }
  g = General:new(extension, "tj010__mouzhanghe", "wei", 4, 4)
  g:addSkills{ "tj010__qiaobian" }
  g = General:new(extension, "tj020__jielidian", "wei", 4, 4)
  g:addSkills{ "tj020__xunxun", "tj020__wangxi" }
  g = General:new(extension, "tj089__xunxu", "wei", 3, 3)
  g:addSkills{ "tj089__diyin", "tj089__boqia" }
  g = General:new(extension, "tj049__haozhao", "wei", 4, 4)
  g:addSkills{ "tj049__zhengu", "tj049__jiancheng" }
  g = General:new(extension, "tj152__zuwuban", "shu", 4, 4)
  g:addSkills{ "tj152__youzhan", "tj152__muyin" }
  U.addFamilyMember(g.trueName, "chenliu_wu") -- 宗族（clan）登记，同族判定用 Utility.FamilyMember
  g = General:new(extension, "tj169__wolongfengchu", "shu", 4, 4)
  g:addSkills{ "tj169__youlong", "tj169__luanfeng" }
  g = General:new(extension, "tj088__guotiying", "wei", 3, 3, General.Female)
  g:addSkills{ "tj088__kanyu", "tj088__zhee" }
  g = General:new(extension, "tj131__mouwuyi", "shu", 4, 4)
  g:addSkills{ "tj131__shibian", "tj131__bibu" }
  g = General:new(extension, "tj085__renwan", "wei", 3, 3, General.Female)
  g:addSkills{ "tj085__juanji", "tj085__renshuang" }
  g = General:new(extension, "tj080__bailingyun", "wei", 3, 3, General.Female)
  g:addSkills{ "tj080__linghui", "tj080__xiace", "tj080__yuxin" }
  g = General:new(extension, "tj036__yangxiu", "wei", 3, 3)
  g:addSkills{ "tj036__danlao", "tj036__jilei", "tj036__jiedui" }
  g = General:new(extension, "tj122__mouwangping", "shu", 5, 5)
  g:addSkills{ "tj122__youyi", "tj122__fangong" }
  g = General:new(extension, "tj297__mouchengong", "qun", 3, 3)
  g:addSkills{ "tj297__mingce", "tj297__zhichi" }
  g = General:new(extension, "tj325__xurong", "qun", 5, 5)
  g:addSkills{ "tj325__xionghuo", "tj325__shajue" }
  g = General:new(extension, "tj234__hanze", "wu", 3, 3)
  g:addSkills{ "tj234__xiashu", "tj234__kuanshi" }
  g = General:new(extension, "tj139__guanyinping", "shu", 3, 3, General.Female)
  g:addSkills{ "tj139__xuehen", "tj139__wuji", "tj139__huxiao" }
  g = General:new(extension, "tj365__shenzhangliao", "god", 5, 5)
  g:addSkills{ "tj365__cuxi", "tj365__duorui", "tj365__zhiti" }
  g = General:new(extension, "tj061__zhouxuan", "wei", 3, 3)
  g:addSkills{ "tj061__wumei", "tj061__zhanmeng" }
  g = General:new(extension, "tj302__moucaifuren", "qun", 3, 3, General.Female)
  g:addSkills{ "tj302__qieting", "tj302__xianzhou" }
  g = General:new(extension, "tj117__jiangwan", "shu", 3, 3)
  g:addSkills{ "tj117__zhenting", "tj117__fangzheng" }
  g = General:new(extension, "tj003__mousimayi", "wei", 3, 3)
  g:addSkills{ "tj003__fankui", "tj003__guicai", "tj003__pingliao" }
  g = General:new(extension, "tj320__xuyou", "qun", 3, 3)
  g:addSkills{ "tj320__chenglve", "tj320__shicai", "tj320__cunmu" }
  g = General:new(extension, "tj170__moumenghuo", "shu", 4, 4)
  g:addSkills{ "tj170__manwang" }
  g:addRelatedSkills{ "tj170__panqin" }
  g = General:new(extension, "tj108__jiezhugeliang", "shu", 3, 3)
  g:addSkills{ "tj108__pomou", "tj108__huomou", "tj108__qimen" }
  g = General:new(extension, "tj333__yangbiao", "qun", 3, 3)
  g:addSkills{ "tj333__zhaohan", "tj333__jinjie", "tj333__yizheng" }
  g = General:new(extension, "tj034__zuzhongyao", "wei", 3, 3)
  g:addSkills{ "tj034__chengqi", "tj034__zuoding", "tj034__baozu" }
  U.addFamilyMember(g.trueName, "yingchuan_zhong") -- 宗族（clan）登记，同族判定用 Utility.FamilyMember
  g = General:new(extension, "tj324__xunchen", "qun", 3, 3)
  g:addSkills{ "tj324__sankuang", "tj324__anyong", "tj324__fenglve" }
  g = General:new(extension, "tj238__mougexuan", "wu", 3, 3)
  g:addSkills{ "tj238__xianyin", "tj238__chigui", "tj238__xishu" }
  g = General:new(extension, "tj319__caiyong", "qun", 3, 3)
  g:addSkills{ "tj319__pizhuan", "tj319__feibai", "tj319__tongbo" }
  g = General:new(extension, "tj047__xinxianying", "wei", 3, 3, General.Female)
  g:addSkills{ "tj047__qingshi", "tj047__jiejie", "tj047__minjian" }
  g = General:new(extension, "tj029__caochong", "wei", 3, 3)
  g:addSkills{ "tj029__duanti", "tj029__chuanshu", "tj029__chengxiang", "tj029__renxin" }
  g = General:new(extension, "tj327__lvlingqi", "qun", 4, 4, General.Female)
  g:addSkills{ "tj327__guowu", "tj327__zhuangrong" }
  g:addRelatedSkills{ "tj327__shenwei", "tj327__wushuang" }
  g = General:new(extension, "tj291__xingyuanshu", "qun", 4, 4)
  g:addSkills{ "tj291__canxi", "tj291__pizhi", "tj291__weidi" }
  Fk:loadTranslationTable{
    ["tj171__chenshi"] = "陈式", ["#tj171__chenshi"] = "裨将可期", ["designer:tj171__chenshi"] = "图鉴",
    ["tj133__mouzhangsong"] = "谋张松", ["#tj133__mouzhangsong"] = "大展宏图", ["designer:tj133__mouzhangsong"] = "图鉴",
    ["tj164__liuba"] = "刘巴", ["#tj164__liuba"] = "清觞月澜", ["designer:tj164__liuba"] = "图鉴",
    ["tj010__mouzhanghe"] = "谋张郃", ["#tj010__mouzhanghe"] = "汉中溃蜀", ["designer:tj010__mouzhanghe"] = "图鉴",
    ["tj020__jielidian"] = "界李典", ["#tj020__jielidian"] = "战场荣耀", ["designer:tj020__jielidian"] = "图鉴",
    ["tj089__xunxu"] = "荀勖", ["#tj089__xunxu"] = "博律明识", ["designer:tj089__xunxu"] = "图鉴",
    ["tj049__haozhao"] = "郝昭", ["#tj049__haozhao"] = "骁勇金衔", ["designer:tj049__haozhao"] = "图鉴",
    ["tj152__zuwuban"] = "族吴班", ["#tj152__zuwuban"] = "激东奋北", ["designer:tj152__zuwuban"] = "图鉴",
    ["tj169__wolongfengchu"] = "卧龙&凤雏", ["#tj169__wolongfengchu"] = "一匡天下", ["designer:tj169__wolongfengchu"] = "图鉴",
    ["tj088__guotiying"] = "郭缇萦", ["#tj088__guotiying"] = "彼岸忘川", ["designer:tj088__guotiying"] = "图鉴",
    ["tj131__mouwuyi"] = "谋吴懿", ["#tj131__mouwuyi"] = "恤下媲子", ["designer:tj131__mouwuyi"] = "图鉴",
    ["tj085__renwan"] = "任婉", ["#tj085__renwan"] = "孤贞不徙", ["designer:tj085__renwan"] = "图鉴",
    ["tj080__bailingyun"] = "柏灵筠", ["#tj080__bailingyun"] = "玲珑心窍", ["designer:tj080__bailingyun"] = "图鉴",
    ["tj036__yangxiu"] = "杨修", ["#tj036__yangxiu"] = "度龙品酥", ["designer:tj036__yangxiu"] = "图鉴",
    ["tj122__mouwangping"] = "谋王平", ["#tj122__mouwangping"] = "佯败溯战", ["designer:tj122__mouwangping"] = "图鉴",
    ["tj297__mouchengong"] = "谋陈宫", ["#tj297__mouchengong"] = "一战而就", ["designer:tj297__mouchengong"] = "图鉴",
    ["tj325__xurong"] = "徐荣", ["#tj325__xurong"] = "玄菟战魔", ["designer:tj325__xurong"] = "图鉴",
    ["tj234__hanze"] = "阚泽", ["#tj234__hanze"] = "密献降书", ["designer:tj234__hanze"] = "图鉴",
    ["tj139__guanyinping"] = "关银屏", ["#tj139__guanyinping"] = "巾帼花舞", ["designer:tj139__guanyinping"] = "图鉴",
    ["tj365__shenzhangliao"] = "神张辽", ["#tj365__shenzhangliao"] = "雁门之刑天", ["designer:tj365__shenzhangliao"] = "图鉴",
    ["tj061__zhouxuan"] = "周宣", ["#tj061__zhouxuan"] = "夜华青乌", ["designer:tj061__zhouxuan"] = "图鉴",
    ["tj302__moucaifuren"] = "谋蔡夫人", ["#tj302__moucaifuren"] = "名门妖媚", ["designer:tj302__moucaifuren"] = "图鉴",
    ["tj117__jiangwan"] = "蒋琬", ["#tj117__jiangwan"] = "乘骥御风", ["designer:tj117__jiangwan"] = "图鉴",
    ["tj003__mousimayi"] = "谋司马懿", ["#tj003__mousimayi"] = "隐龙如晦", ["designer:tj003__mousimayi"] = "图鉴",
    ["tj320__xuyou"] = "许攸", ["#tj320__xuyou"] = "帷幄擎炬", ["designer:tj320__xuyou"] = "图鉴",
    ["tj170__moumenghuo"] = "谋孟获", ["#tj170__moumenghuo"] = "朦情伉俪", ["designer:tj170__moumenghuo"] = "图鉴",
    ["tj108__jiezhugeliang"] = "界诸葛亮", ["#tj108__jiezhugeliang"] = "谋定天下", ["designer:tj108__jiezhugeliang"] = "图鉴",
    ["tj333__yangbiao"] = "杨彪", ["#tj333__yangbiao"] = "祈天兴汉", ["designer:tj333__yangbiao"] = "图鉴",
    ["tj034__zuzhongyao"] = "族钟繇", ["#tj034__zuzhongyao"] = "钟桂香蒲", ["designer:tj034__zuzhongyao"] = "图鉴",
    ["tj324__xunchen"] = "荀谌", ["#tj324__xunchen"] = "鸿雪寒山", ["designer:tj324__xunchen"] = "图鉴",
    ["tj238__mougexuan"] = "谋葛玄", ["#tj238__mougexuan"] = "鹤唳九霄", ["designer:tj238__mougexuan"] = "图鉴",
    ["tj319__caiyong"] = "蔡邕", ["#tj319__caiyong"] = "大鸿儒", ["designer:tj319__caiyong"] = "图鉴",
    ["tj047__xinxianying"] = "辛宪英", ["#tj047__xinxianying"] = "战场绝版", ["designer:tj047__xinxianying"] = "图鉴",
    ["tj029__caochong"] = "曹冲", ["#tj029__caochong"] = "聪察岐嶷", ["designer:tj029__caochong"] = "图鉴",
    ["tj327__lvlingqi"] = "吕玲绮", ["#tj327__lvlingqi"] = "战场绝版", ["designer:tj327__lvlingqi"] = "图鉴",
    ["tj291__xingyuanshu"] = "星袁术", ["#tj291__xingyuanshu"] = "狂貔猖貅", ["designer:tj291__xingyuanshu"] = "图鉴",
  }
end
