// 인기 클래식 Winamp 스킨 10종의 색을 뽑아 다시 구성한 내장 테마
// 색 값은 각 스킨의 pledit.txt·viscolor.txt와 그림의 대표 색에서 가져옴. 그림 자체는 쓰지 않음

extension Theme {
    public static let base291 = Theme(
        name: "베이스 2.91", inspiredBy: "base-2.91",
        body: RGB(hex: "#3B3B4F")!, bodyLight: RGB(hex: "#6E6E8C")!, bodyDark: RGB(hex: "#14141C")!,
        titleActive: RGB(hex: "#2E3A7A")!, titleInactive: RGB(hex: "#33334A")!, titleText: RGB(hex: "#E6E6F0")!,
        display: RGB(hex: "#000000")!, displayText: RGB(hex: "#00E000")!, displayDim: RGB(hex: "#00E000")!.mixed(with: RGB(hex: "#000000")!, 0.78),
        button: RGB(hex: "#4C4C64")!, buttonText: RGB(hex: "#DCDCE8")!, accent: RGB(hex: "#00E000")!,
        listText: RGB(hex: "#00FF00")!, listCurrent: RGB(hex: "#FFFFFF")!, listBackground: RGB(hex: "#000000")!, listSelected: RGB(hex: "#0000C6")!,
        vis: ["#000000", "#182129", "#EF3110", "#CE2910", "#D65A00", "#D66600", "#D67300", "#C67B08", "#DEA518", "#D6B521", "#BDDE29", "#94DE21", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696"].map { RGB(hex: $0)! }
    )

    public static let bento = Theme(
        name: "벤토", inspiredBy: "Bento Classified",
        body: RGB(hex: "#14161A")!, bodyLight: RGB(hex: "#3A3F4C")!, bodyDark: RGB(hex: "#050607")!,
        titleActive: RGB(hex: "#333745")!, titleInactive: RGB(hex: "#1E2027")!, titleText: RGB(hex: "#C8D4DA")!,
        display: RGB(hex: "#08090A")!, displayText: RGB(hex: "#A2C1CC")!, displayDim: RGB(hex: "#A2C1CC")!.mixed(with: RGB(hex: "#08090A")!, 0.78),
        button: RGB(hex: "#262A33")!, buttonText: RGB(hex: "#C8D2D8")!, accent: RGB(hex: "#E2852B")!,
        listText: RGB(hex: "#93AFB9")!, listCurrent: RGB(hex: "#E6E6E6")!, listBackground: RGB(hex: "#08090A")!, listSelected: RGB(hex: "#313540")!,
        vis: ["#08090A", "#08090A", "#839196", "#7E8C91", "#7A888D", "#768489", "#728085", "#6E7C81", "#6A787D", "#667479", "#627075", "#5E6C71", "#5A686D", "#566469", "#526065", "#4E5C61", "#4A585D", "#526166", "#667479", "#667479", "#667479", "#667479", "#667479", "#A2C1CC"].map { RGB(hex: $0)! }
    )

    public static let nucleo = Theme(
        name: "뉴클레오", inspiredBy: "Nucleo NLog",
        body: RGB(hex: "#F4D9A9")!, bodyLight: RGB(hex: "#FFF3DC")!, bodyDark: RGB(hex: "#B89A66")!,
        titleActive: RGB(hex: "#E6C48A")!, titleInactive: RGB(hex: "#EAD6B2")!, titleText: RGB(hex: "#56391D")!,
        display: RGB(hex: "#F7E4BF")!, displayText: RGB(hex: "#7A5A2C")!, displayDim: RGB(hex: "#7A5A2C")!.mixed(with: RGB(hex: "#F7E4BF")!, 0.78),
        button: RGB(hex: "#EBD2A4")!, buttonText: RGB(hex: "#56391D")!, accent: RGB(hex: "#C0652A")!,
        listText: RGB(hex: "#A28757")!, listCurrent: RGB(hex: "#56391D")!, listBackground: RGB(hex: "#F4D9A9")!, listSelected: RGB(hex: "#E5C792")!,
        vis: ["#F4D9A9", "#F4D9A9", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#DAC090", "#D0B585", "#C3A878", "#AF9565", "#A28757", "#BEA373"].map { RGB(hex: $0)! }
    )

    public static let winamp3 = Theme(
        name: "윈앰프3", inspiredBy: "Winamp3",
        body: RGB(hex: "#1E1E24")!, bodyLight: RGB(hex: "#4A4A55")!, bodyDark: RGB(hex: "#000000")!,
        titleActive: RGB(hex: "#3B3B44")!, titleInactive: RGB(hex: "#25252B")!, titleText: RGB(hex: "#F0F0F0")!,
        display: RGB(hex: "#000000")!, displayText: RGB(hex: "#C4FFC4")!, displayDim: RGB(hex: "#C4FFC4")!.mixed(with: RGB(hex: "#000000")!, 0.78),
        button: RGB(hex: "#3A3836")!, buttonText: RGB(hex: "#E2DDD6")!, accent: RGB(hex: "#8FD0FF")!,
        listText: RGB(hex: "#C4FFC4")!, listCurrent: RGB(hex: "#FFFF00")!, listBackground: RGB(hex: "#000000")!, listSelected: RGB(hex: "#000080")!,
        vis: ["#000000", "#000000", "#EF3110", "#CE2910", "#D65A00", "#D66600", "#D67300", "#C67B08", "#DEA518", "#D6B521", "#BDDE29", "#94DE21", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696"].map { RGB(hex: $0)! }
    )

    public static let darkamp = Theme(
        name: "다크앰프", inspiredBy: "DarkAmp",
        body: RGB(hex: "#0B0B0B")!, bodyLight: RGB(hex: "#2A2A2A")!, bodyDark: RGB(hex: "#000000")!,
        titleActive: RGB(hex: "#2A1206")!, titleInactive: RGB(hex: "#141414")!, titleText: RGB(hex: "#CA5B08")!,
        display: RGB(hex: "#000000")!, displayText: RGB(hex: "#CA5B08")!, displayDim: RGB(hex: "#CA5B08")!.mixed(with: RGB(hex: "#000000")!, 0.78),
        button: RGB(hex: "#1A1A1A")!, buttonText: RGB(hex: "#CA5B08")!, accent: RGB(hex: "#E06A10")!,
        listText: RGB(hex: "#CA5B08")!, listCurrent: RGB(hex: "#FF2A1A")!, listBackground: RGB(hex: "#000000")!, listSelected: RGB(hex: "#640F0F")!,
        vis: ["#000000", "#000000", "#C58030", "#C57F2E", "#C57E2C", "#C4772A", "#C47328", "#C46626", "#C46324", "#C45A22", "#C45720", "#C3521E", "#C34C1D", "#BC481B", "#BB461A", "#B83F19", "#B33B18", "#B33B17", "#AF3916", "#AD3915", "#AB2B14", "#A82D13", "#A83313", "#A73412"].map { RGB(hex: $0)! }
    )

    public static let zelda = Theme(
        name: "젤다앰프", inspiredBy: "Zelda Amp 3",
        body: RGB(hex: "#14201A")!, bodyLight: RGB(hex: "#3E6B48")!, bodyDark: RGB(hex: "#04070A")!,
        titleActive: RGB(hex: "#295030")!, titleInactive: RGB(hex: "#1C3022")!, titleText: RGB(hex: "#F2E6B0")!,
        display: RGB(hex: "#000000")!, displayText: RGB(hex: "#DECAFF")!, displayDim: RGB(hex: "#DECAFF")!.mixed(with: RGB(hex: "#000000")!, 0.78),
        button: RGB(hex: "#22382A")!, buttonText: RGB(hex: "#E8DDB0")!, accent: RGB(hex: "#D4AF37")!,
        listText: RGB(hex: "#DECAFF")!, listCurrent: RGB(hex: "#B7FFFF")!, listBackground: RGB(hex: "#000000")!, listSelected: RGB(hex: "#433454")!,
        vis: ["#004000", "#004000", "#004000", "#005100", "#006600", "#007900", "#009100", "#00A800", "#00BB00", "#00CE00", "#00E600", "#00D900", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#009F00"].map { RGB(hex: $0)! }
    )

    public static let deusex = Theme(
        name: "데우스 엑스", inspiredBy: "Deus Ex Amp",
        body: RGB(hex: "#29292A")!, bodyLight: RGB(hex: "#555558")!, bodyDark: RGB(hex: "#0E0E0F")!,
        titleActive: RGB(hex: "#4A4A4E")!, titleInactive: RGB(hex: "#333335")!, titleText: RGB(hex: "#F2F2F2")!,
        display: RGB(hex: "#1A1A1B")!, displayText: RGB(hex: "#C8C4C8")!, displayDim: RGB(hex: "#C8C4C8")!.mixed(with: RGB(hex: "#1A1A1B")!, 0.78),
        button: RGB(hex: "#3A3A3C")!, buttonText: RGB(hex: "#E0DCE0")!, accent: RGB(hex: "#D9A441")!,
        listText: RGB(hex: "#C8C4C8")!, listCurrent: RGB(hex: "#FFFFFF")!, listBackground: RGB(hex: "#404040")!, listSelected: RGB(hex: "#888488")!,
        vis: ["#282828", "#282828", "#FFFFFF", "#FFFFFF", "#FFFFFF", "#FFFAFF", "#F8F4F8", "#E8E8F0", "#E0D8E8", "#D0CCE0", "#B8B0D0", "#A8A4C8", "#5A5AC8", "#504890", "#403888", "#302C78", "#281C70", "#181068", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696"].map { RGB(hex: $0)! }
    )

    public static let microchip = Theme(
        name: "마이크로칩", inspiredBy: "Microchip 2",
        body: RGB(hex: "#006440")!, bodyLight: RGB(hex: "#1F9A68")!, bodyDark: RGB(hex: "#003020")!,
        titleActive: RGB(hex: "#00553A")!, titleInactive: RGB(hex: "#004A33")!, titleText: RGB(hex: "#E8F5E0")!,
        display: RGB(hex: "#001A10")!, displayText: RGB(hex: "#00FF00")!, displayDim: RGB(hex: "#00FF00")!.mixed(with: RGB(hex: "#001A10")!, 0.78),
        button: RGB(hex: "#C0C0C0")!, buttonText: RGB(hex: "#103020")!, accent: RGB(hex: "#FFD24A")!,
        listText: RGB(hex: "#00FF00")!, listCurrent: RGB(hex: "#FFFF00")!, listBackground: RGB(hex: "#008080")!, listSelected: RGB(hex: "#007070")!,
        vis: ["#000000", "#008080", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#008080"].map { RGB(hex: $0)! }
    )

    public static let nucleoSilver = Theme(
        name: "뉴클레오 실버", inspiredBy: "Nucleo NLog v1.02",
        body: RGB(hex: "#C7C1B8")!, bodyLight: RGB(hex: "#EDEBE8")!, bodyDark: RGB(hex: "#948C82")!,
        titleActive: RGB(hex: "#F5DEB6")!, titleInactive: RGB(hex: "#DCD8D3")!, titleText: RGB(hex: "#56391D")!,
        display: RGB(hex: "#F4E6C0")!, displayText: RGB(hex: "#56391D")!, displayDim: RGB(hex: "#56391D")!.mixed(with: RGB(hex: "#F4E6C0")!, 0.78),
        button: RGB(hex: "#DCD8D3")!, buttonText: RGB(hex: "#3A3530")!, accent: RGB(hex: "#A28757")!,
        listText: RGB(hex: "#A28757")!, listCurrent: RGB(hex: "#56391D")!, listBackground: RGB(hex: "#F4D9A9")!, listSelected: RGB(hex: "#E5C792")!,
        vis: ["#F4D9A9", "#F4D9A9", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#DAC090", "#D0B585", "#C3A878", "#AF9565", "#A28757", "#BEA373"].map { RGB(hex: $0)! }
    )

    public static let aqua = Theme(
        name: "아쿠아", inspiredBy: "Mac OS X",
        body: RGB(hex: "#ECECEC")!, bodyLight: RGB(hex: "#FFFFFF")!, bodyDark: RGB(hex: "#A8A8A8")!,
        titleActive: RGB(hex: "#D6D6D6")!, titleInactive: RGB(hex: "#E8E8E8")!, titleText: RGB(hex: "#2A2A2A")!,
        display: RGB(hex: "#000000")!, displayText: RGB(hex: "#E6E6E6")!, displayDim: RGB(hex: "#E6E6E6")!.mixed(with: RGB(hex: "#000000")!, 0.78),
        button: RGB(hex: "#F8F8F8")!, buttonText: RGB(hex: "#2A2A2A")!, accent: RGB(hex: "#3A8EF6")!,
        listText: RGB(hex: "#E6E6E6")!, listCurrent: RGB(hex: "#84CBFC")!, listBackground: RGB(hex: "#000000")!, listSelected: RGB(hex: "#646464")!,
        vis: ["#7C7C7C", "#000000", "#737373", "#848484", "#939393", "#A2A2A2", "#B1B1B1", "#C0C0C0", "#CECECE", "#D7D7D7", "#E0E0E0", "#E0E0E0", "#D2D2D2", "#C3C3C3", "#B4B4B4", "#A5A5A5", "#7C7C7C", "#737373", "#696969", "#E0E0E0", "#E0E0E0", "#E0E0E0", "#E0E0E0", "#84CBFC"].map { RGB(hex: $0)! }
    )

    public static let builtIns: [Theme] = [.base291, .bento, .nucleo, .winamp3, .darkamp, .zelda, .deusex, .microchip, .nucleoSilver, .aqua]
}
