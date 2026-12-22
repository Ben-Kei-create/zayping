import Foundation

struct TriviaBank {
    // 問題文は「{漢字|よみ}」の形で書く。よみがそのまま入力するかなになる。
    static let items: [TriviaItem] = [
        // 動物 - Animals
        TriviaItem(category: .animals, text: "タコの{心臓|しんぞう}は{三|みっ}つある",
                   explanation: "全身に血液を送る心臓が1つ、えらに血液を送る心臓が2つ、合わせて3つあります。", difficulty: .easy),
        TriviaItem(category: .animals, text: "カタツムリには{一万本|いちまんぼん}もの{歯|は}がある",
                   explanation: "歯舌（しぜつ）という器官に細かい歯が並びます。数は種類によって大きく違い、1万本を超えるものもいます。", difficulty: .easy),
        TriviaItem(category: .animals, text: "{野生|やせい}のキリンは{夜|よる}にほとんど{眠|ねむ}らない",
                   explanation: "野生の3頭を調べた研究では、夜の睡眠は平均9分ほどでした。動物園では1日に4時間ほど眠るという報告もあります。", difficulty: .easy),
        TriviaItem(category: .animals, text: "イルカは{片目|かため}を{開|あ}けたまま{眠|ねむ}る",
                   explanation: "脳を半分ずつ休ませる「半球睡眠」を行い、泳ぎながら眠ることができます。", difficulty: .normal),
        TriviaItem(category: .animals, text: "ラッコは{海藻|かいそう}を{体|からだ}に{巻|ま}いて{眠|ねむ}る",
                   explanation: "波に流されないよう、海底から伸びるコンブの仲間を体に巻きつけて眠ることがあります。", difficulty: .normal),
        TriviaItem(category: .animals, text: "フラミンゴがピンクなのは{餌|えさ}のおかげ",
                   explanation: "ひなは灰色や白っぽい色をしています。藻や小さなエビに含まれる色素で、だんだんピンクに染まります。", difficulty: .normal),
        TriviaItem(category: .animals, text: "ゴリラは{胸|むね}を{平手|ひらて}でたたく",
                   explanation: "握りこぶしではなく、軽く丸めた手のひらでたたきます。体の大きさなどを周りに伝えていると考えられています。", difficulty: .normal),
        TriviaItem(category: .animals, text: "ハチドリは{後|うし}ろ{向|む}きにも{飛|と}ぶことができる",
                   explanation: "翼を8の字を描くように動かし、空中で止まることも、後ろへ下がることもできます。", difficulty: .hard),
        TriviaItem(category: .animals, text: "カメレオンの{舌|した}は{体|からだ}より{長|なが}く{伸|の}びる",
                   explanation: "体の長さの2倍近くまで伸びる種類もいます。目にも留まらない速さで獲物を捕らえます。", difficulty: .hard),
        TriviaItem(category: .animals, text: "ミツバチはゼロという{考|かんが}え{方|かた}を{理解|りかい}できる",
                   explanation: "2018年に発表された実験で、ミツバチは「何もない」を1より小さい数として扱えることが示されました。", difficulty: .hard),

        // 科学 - Science
        TriviaItem(category: .science, text: "{雷|かみなり}は{太陽|たいよう}の{表面|ひょうめん}より{熱|あつ}い",
                   explanation: "雷が通った空気は約3万度に達します。太陽の表面は約6千度なので、およそ5倍です。", difficulty: .easy),
        TriviaItem(category: .science, text: "ダイヤモンドは{燃|も}やすことができる",
                   explanation: "ダイヤモンドは炭素のかたまりです。酸素の中で高温に熱すると、燃えて二酸化炭素になります。", difficulty: .easy),
        TriviaItem(category: .science, text: "お{湯|ゆ}が{水|みず}より{早|はや}く{凍|こお}ることがある",
                   explanation: "「ムペンバ効果」と呼ばれます。いつも起こるわけではなく、起こる条件や理由は今も議論されています。", difficulty: .normal),
        TriviaItem(category: .science, text: "バナナはごくわずかに{放射線|ほうしゃせん}を{出|だ}している",
                   explanation: "バナナに多いカリウムの一部が、もともと放射線を出すためです。ごくわずかなので、食べても問題ありません。", difficulty: .normal),
        TriviaItem(category: .science, text: "{人|ひと}は{一生|いっしょう}で{地球|ちきゅう}を{二周|にしゅう}{以上|いじょう}{歩|ある}く",
                   explanation: "1日5千歩、歩幅70cmで80年歩くと約10万km。地球およそ2周半分になります。", difficulty: .hard),
        TriviaItem(category: .science, text: "ガラスは{固体|こたい}なのに{結晶|けっしょう}になっていない",
                   explanation: "原子が規則正しく並んでいない固体で、「非晶質（アモルファス）」と呼ばれます。", difficulty: .hard),

        // 歴史 - History
        TriviaItem(category: .history, text: "クレオパトラはピラミッドよりスマホに{近|ちか}い{時代|じだい}の{人|ひと}",
                   explanation: "大ピラミッドが建ったのは、クレオパトラが生まれる約2500年前。スマホの登場は、生まれてから約2100年後です。", difficulty: .normal),
        TriviaItem(category: .history, text: "{明治|めいじ}のカレーには{蛙|かえる}が{入|はい}っていた",
                   explanation: "明治5年（1872年）の料理書『西洋料理指南』に載ったカレーの作り方には、材料として蛙が書かれています。", difficulty: .normal),
        TriviaItem(category: .history, text: "オックスフォード{大学|だいがく}はアステカの{都|みやこ}より{古|ふる}い",
                   explanation: "オックスフォードでは1096年には授業が行われていました。アステカの都ができたのは1325年とされます。", difficulty: .hard),
        TriviaItem(category: .history, text: "ナポレオンは{実|じつ}は{背|せ}が{低|ひく}くなかった",
                   explanation: "身長は約170cmと考えられ、当時のフランスの男性としては平均以上でした。", difficulty: .easy),
        TriviaItem(category: .history, text: "サメは{恐竜|きょうりゅう}より{古|ふる}くから{地球|ちきゅう}にいる",
                   explanation: "サメの仲間は4億年以上前に現れました。恐竜が現れたのは約2億3千万年前です。", difficulty: .normal),

        // 食べ物 - Food
        TriviaItem(category: .food, text: "ハチミツは{何年|なんねん}たっても{腐|くさ}りにくい",
                   explanation: "水分が少なく酸性なので、細菌が増えにくいためです。1歳未満の赤ちゃんには食べさせないでください。", difficulty: .easy),
        TriviaItem(category: .food, text: "イチゴのつぶつぶは{種|たね}ではなく{果実|かじつ}",
                   explanation: "つぶの一つ一つが果実で、種はその中にあります。赤い部分は、茎の先がふくらんだものです。", difficulty: .easy),
        TriviaItem(category: .food, text: "カカオ{豆|まめ}は{昔|むかし}お{金|かね}として{使|つか}われた",
                   explanation: "アステカなどの中央アメリカの文明では、カカオ豆が買い物の支払いに使われていました。", difficulty: .normal),
        TriviaItem(category: .food, text: "ポテトチップスの{有名|ゆうめい}な{誕生話|たんじょうばなし}は{作|つく}り{話|ばなし}",
                   explanation: "「客の苦情に怒った料理人が作った」という話が有名ですが、それより前の料理書に、よく似た作り方が載っています。", difficulty: .normal),
        TriviaItem(category: .food, text: "キュウリの{九割|きゅうわり}{以上|いじょう}は{水分|すいぶん}",
                   explanation: "約95%が水分です。野菜の中でも特に水分が多い部類に入ります。", difficulty: .easy),
        TriviaItem(category: .food, text: "わさびはすりおろすと{初|はじ}めて{辛|から}くなる",
                   explanation: "細胞が壊れると、中の成分と酵素が混ざって辛味が生まれます。時間がたつと辛味は飛んでいきます。", difficulty: .hard),

        // 人体 - Human Body
        TriviaItem(category: .body, text: "{鼻|はな}には{約|やく}{四百|よんひゃく}{種類|しゅるい}のにおいセンサーがある",
                   explanation: "いくつものセンサーの反応の組み合わせで、たくさんのにおいをかぎ分けています。", difficulty: .normal),
        TriviaItem(category: .body, text: "{赤|あか}ちゃんの{骨|ほね}は{大人|おとな}より{多|おお}い",
                   explanation: "生まれたときは約300個。成長するにつれてくっつき、大人では約206個になります。", difficulty: .easy),
        TriviaItem(category: .body, text: "{胃|い}の{酸|さん}は{鉄|てつ}も{溶|と}かすほど{強|つよ}い",
                   explanation: "胃酸の主な成分は塩酸です。胃の内側は粘液で守られているので、普段は自分の胃を溶かしません。", difficulty: .easy),
        TriviaItem(category: .body, text: "くしゃみは{新幹線|しんかんせん}ほど{速|はや}くない",
                   explanation: "「時速300km」という説が有名ですが、実際に測った研究では秒速4.5m、時速にして約16kmでした。", difficulty: .normal),
        TriviaItem(category: .body, text: "{脳|のう}は{体|からだ}のエネルギーの{二割|にわり}を{使|つか}う",
                   explanation: "重さは体重の約2%しかないのに、安静にしているときのエネルギーの約20%を使います。", difficulty: .hard),

        // 宇宙 - Space
        TriviaItem(category: .space, text: "{宇宙|うちゅう}では{音|おと}がほとんど{伝|つた}わらない",
                   explanation: "音は空気などを震わせて伝わります。宇宙空間には、震えるものがほとんどありません。", difficulty: .easy),
        TriviaItem(category: .space, text: "{地球|ちきゅう}の{自転|じてん}は{二十四|にじゅうよ}{時間|じかん}より{短|みじか}い",
                   explanation: "1回転にかかるのは約23時間56分です。太陽の周りも回っているため、昼と夜のくり返しは24時間になります。", difficulty: .easy),
        TriviaItem(category: .space, text: "{金星|きんせい}は{一回転|いっかいてん}に{一年|いちねん}より{長|なが}くかかる",
                   explanation: "金星が太陽を1周するのは約225日、1回転するのは約243日です。", difficulty: .normal),
        TriviaItem(category: .space, text: "{中性子星|ちゅうせいしせい}はスプーン{一杯|いっぱい}で{十億|じゅうおく}トンを{超|こ}える",
                   explanation: "重い星が爆発した後に残る天体です。太陽ほどの重さが、直径20kmほどに詰まっています。", difficulty: .hard),
        TriviaItem(category: .space, text: "{宇宙|うちゅう}の{星|ほし}は{地球|ちきゅう}の{砂浜|すなはま}の{砂|すな}より{多|おお}い",
                   explanation: "どちらも大まかな推定ですが、観測できる宇宙の星の数は、世界中の砂浜の砂粒より多いとされています。", difficulty: .normal),

        // 言葉 - Language
        TriviaItem(category: .language, text: "{日本|にほん}の{伝統色|でんとうしょく}は{四百|よんひゃく}{色|しょく}{以上|いじょう}ある",
                   explanation: "数え方によって変わりますが、「鴇色（ときいろ）」「空五倍子色（うつぶしいろ）」など独特な名前が残っています。", difficulty: .normal),
        TriviaItem(category: .language, text: "オーケーは{冗談|じょうだん}から{生|う}まれた{言葉|ことば}",
                   explanation: "1839年のアメリカの新聞で、「all correct」をわざと間違えて「oll korrect」と略したのが始まりとされます。", difficulty: .easy),
        TriviaItem(category: .language, text: "たいとという{漢字|かんじ}は{八十四|はちじゅうよん}{画|かく}もある",
                   explanation: "「雲」を3つ、「龍」を3つ重ねた字です。名字に使われたといわれますが、実際に使われたかははっきりしません。", difficulty: .hard),

        // 雑学 - Random
        TriviaItem(category: .random, text: "{今|いま}のじゃんけんは{日本|にほん}で{生|う}まれた",
                   explanation: "中国から伝わった拳遊びをもとに、江戸時代から明治時代にかけて今の形になったと考えられています。", difficulty: .easy),
        TriviaItem(category: .random, text: "{青信号|あおしんごう}の{色|いろ}は{実|じつ}は{緑|みどり}に{近|ちか}い",
                   explanation: "日本語では昔から、緑色のものも広く「青」と呼んできました。「青菜」や「青りんご」も同じです。", difficulty: .easy),
        TriviaItem(category: .random, text: "トランプのキングにはモデルがいる",
                   explanation: "フランスの伝統では、スペードはダビデ王、ハートはカール大帝、ダイヤはカエサル、クラブはアレクサンドロス大王とされます。", difficulty: .normal),
        TriviaItem(category: .random, text: "{自動販売機|じどうはんばいき}は{日本|にほん}に{約|やく}{四百万台|よんひゃくまんだい}ある",
                   explanation: "2023年末で約393万台（両替機などの自動サービス機を含む）。およそ32人に1台の計算です。", difficulty: .normal),
        TriviaItem(category: .random, text: "{一円玉|いちえんだま}は{水|みず}に{浮|う}く",
                   explanation: "アルミニウムは水より重いのですが、そっと置くと表面張力で水面に浮かびます。", difficulty: .easy),
        TriviaItem(category: .random, text: "{世界一|せかいいち}{短|みじか}い{戦争|せんそう}は{四十分|よんじゅっぷん}ほどで{終|お}わった",
                   explanation: "1896年のイギリスとザンジバルの戦争です。38分から45分ほどで終わったとされます。", difficulty: .hard),
        TriviaItem(category: .random, text: "{人間|にんげん}とキリンの{首|くび}の{骨|ほね}の{数|かず}は{同|おな}じ",
                   explanation: "どちらも7個です。キリンは1個1個の骨がとても長くなっています。", difficulty: .normal),
        TriviaItem(category: .random, text: "エベレストの{頂上|ちょうじょう}には{海|うみ}の{生|い}き{物|もの}の{化石|かせき}がある",
                   explanation: "山頂付近の岩は、大昔に海の底でたまったものです。大陸どうしがぶつかって押し上げられました。", difficulty: .hard),
    ]

    static func items(for category: TriviaCategory?, difficulty: Difficulty?) -> [TriviaItem] {
        var filtered = items
        if let category = category {
            filtered = filtered.filter { $0.category == category }
        }
        if let difficulty = difficulty {
            filtered = filtered.filter { $0.difficulty == difficulty }
        }
        return filtered.shuffled()
    }

    static func randomItems(count: Int, difficulty: Difficulty) -> [TriviaItem] {
        let pool = items.filter { $0.difficulty == difficulty || (difficulty == .normal) }
        return Array(pool.shuffled().prefix(count))
    }
}
