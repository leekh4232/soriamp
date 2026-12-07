namespace SoriAmp.Core
{
    // 인기 클래식 Winamp 스킨 10종의 색을 뽑아 다시 구성한 내장 테마
    // 색 값은 각 스킨의 pledit.txt·viscolor.txt와 그림의 대표 색에서 가져옴. 그림 자체는 쓰지 않음
    // 공유 인스턴스이므로 고치려면 Clone()한 뒤에 고침
    public sealed partial class Theme
    {
        static RGB H(string hex) => RGB.Hex(hex);
        static RGB[] V(params string[] hex) => System.Array.ConvertAll(hex, RGB.Hex);
        public static readonly Theme Base291 = new Theme(
            name: "베이스 2.91", inspiredBy: "base-2.91",
            body: H("#3B3B4F"), bodyLight: H("#6E6E8C"), bodyDark: H("#14141C"),
            titleActive: H("#2E3A7A"), titleInactive: H("#33334A"), titleText: H("#E6E6F0"),
            display: H("#000000"), displayText: H("#00E000"), displayDim: H("#00E000").Mixed(H("#000000"), 0.78),
            button: H("#4C4C64"), buttonText: H("#DCDCE8"), accent: H("#00E000"),
            listText: H("#00FF00"), listCurrent: H("#FFFFFF"), listBackground: H("#000000"), listSelected: H("#0000C6"),
            vis: V("#000000", "#182129", "#EF3110", "#CE2910", "#D65A00", "#D66600", "#D67300", "#C67B08", "#DEA518", "#D6B521", "#BDDE29", "#94DE21", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696")
        );
        public static readonly Theme Bento = new Theme(
            name: "벤토", inspiredBy: "Bento Classified",
            body: H("#14161A"), bodyLight: H("#3A3F4C"), bodyDark: H("#050607"),
            titleActive: H("#333745"), titleInactive: H("#1E2027"), titleText: H("#C8D4DA"),
            display: H("#08090A"), displayText: H("#A2C1CC"), displayDim: H("#A2C1CC").Mixed(H("#08090A"), 0.78),
            button: H("#262A33"), buttonText: H("#C8D2D8"), accent: H("#E2852B"),
            listText: H("#93AFB9"), listCurrent: H("#E6E6E6"), listBackground: H("#08090A"), listSelected: H("#313540"),
            vis: V("#08090A", "#08090A", "#839196", "#7E8C91", "#7A888D", "#768489", "#728085", "#6E7C81", "#6A787D", "#667479", "#627075", "#5E6C71", "#5A686D", "#566469", "#526065", "#4E5C61", "#4A585D", "#526166", "#667479", "#667479", "#667479", "#667479", "#667479", "#A2C1CC")
        );
        public static readonly Theme Nucleo = new Theme(
            name: "뉴클레오", inspiredBy: "Nucleo NLog",
            body: H("#F4D9A9"), bodyLight: H("#FFF3DC"), bodyDark: H("#B89A66"),
            titleActive: H("#E6C48A"), titleInactive: H("#EAD6B2"), titleText: H("#56391D"),
            display: H("#F7E4BF"), displayText: H("#7A5A2C"), displayDim: H("#7A5A2C").Mixed(H("#F7E4BF"), 0.78),
            button: H("#EBD2A4"), buttonText: H("#56391D"), accent: H("#C0652A"),
            listText: H("#A28757"), listCurrent: H("#56391D"), listBackground: H("#F4D9A9"), listSelected: H("#E5C792"),
            vis: V("#F4D9A9", "#F4D9A9", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#DAC090", "#D0B585", "#C3A878", "#AF9565", "#A28757", "#BEA373")
        );
        public static readonly Theme Winamp3 = new Theme(
            name: "윈앰프3", inspiredBy: "Winamp3",
            body: H("#1E1E24"), bodyLight: H("#4A4A55"), bodyDark: H("#000000"),
            titleActive: H("#3B3B44"), titleInactive: H("#25252B"), titleText: H("#F0F0F0"),
            display: H("#000000"), displayText: H("#C4FFC4"), displayDim: H("#C4FFC4").Mixed(H("#000000"), 0.78),
            button: H("#3A3836"), buttonText: H("#E2DDD6"), accent: H("#8FD0FF"),
            listText: H("#C4FFC4"), listCurrent: H("#FFFF00"), listBackground: H("#000000"), listSelected: H("#000080"),
            vis: V("#000000", "#000000", "#EF3110", "#CE2910", "#D65A00", "#D66600", "#D67300", "#C67B08", "#DEA518", "#D6B521", "#BDDE29", "#94DE21", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696")
        );
        public static readonly Theme Darkamp = new Theme(
            name: "다크앰프", inspiredBy: "DarkAmp",
            body: H("#0B0B0B"), bodyLight: H("#2A2A2A"), bodyDark: H("#000000"),
            titleActive: H("#2A1206"), titleInactive: H("#141414"), titleText: H("#CA5B08"),
            display: H("#000000"), displayText: H("#CA5B08"), displayDim: H("#CA5B08").Mixed(H("#000000"), 0.78),
            button: H("#1A1A1A"), buttonText: H("#CA5B08"), accent: H("#E06A10"),
            listText: H("#CA5B08"), listCurrent: H("#FF2A1A"), listBackground: H("#000000"), listSelected: H("#640F0F"),
            vis: V("#000000", "#000000", "#C58030", "#C57F2E", "#C57E2C", "#C4772A", "#C47328", "#C46626", "#C46324", "#C45A22", "#C45720", "#C3521E", "#C34C1D", "#BC481B", "#BB461A", "#B83F19", "#B33B18", "#B33B17", "#AF3916", "#AD3915", "#AB2B14", "#A82D13", "#A83313", "#A73412")
        );
        public static readonly Theme Zelda = new Theme(
            name: "젤다앰프", inspiredBy: "Zelda Amp 3",
            body: H("#14201A"), bodyLight: H("#3E6B48"), bodyDark: H("#04070A"),
            titleActive: H("#295030"), titleInactive: H("#1C3022"), titleText: H("#F2E6B0"),
            display: H("#000000"), displayText: H("#DECAFF"), displayDim: H("#DECAFF").Mixed(H("#000000"), 0.78),
            button: H("#22382A"), buttonText: H("#E8DDB0"), accent: H("#D4AF37"),
            listText: H("#DECAFF"), listCurrent: H("#B7FFFF"), listBackground: H("#000000"), listSelected: H("#433454"),
            vis: V("#004000", "#004000", "#004000", "#005100", "#006600", "#007900", "#009100", "#00A800", "#00BB00", "#00CE00", "#00E600", "#00D900", "#29CE10", "#32BE10", "#39B510", "#319C08", "#299400", "#188408", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#009F00")
        );
        public static readonly Theme Deusex = new Theme(
            name: "데우스 엑스", inspiredBy: "Deus Ex Amp",
            body: H("#29292A"), bodyLight: H("#555558"), bodyDark: H("#0E0E0F"),
            titleActive: H("#4A4A4E"), titleInactive: H("#333335"), titleText: H("#F2F2F2"),
            display: H("#1A1A1B"), displayText: H("#C8C4C8"), displayDim: H("#C8C4C8").Mixed(H("#1A1A1B"), 0.78),
            button: H("#3A3A3C"), buttonText: H("#E0DCE0"), accent: H("#D9A441"),
            listText: H("#C8C4C8"), listCurrent: H("#FFFFFF"), listBackground: H("#404040"), listSelected: H("#888488"),
            vis: V("#282828", "#282828", "#FFFFFF", "#FFFFFF", "#FFFFFF", "#FFFAFF", "#F8F4F8", "#E8E8F0", "#E0D8E8", "#D0CCE0", "#B8B0D0", "#A8A4C8", "#5A5AC8", "#504890", "#403888", "#302C78", "#281C70", "#181068", "#FFFFFF", "#D6D6DE", "#B5BDBD", "#A0AAAF", "#949CA5", "#969696")
        );
        public static readonly Theme Microchip = new Theme(
            name: "마이크로칩", inspiredBy: "Microchip 2",
            body: H("#006440"), bodyLight: H("#1F9A68"), bodyDark: H("#003020"),
            titleActive: H("#00553A"), titleInactive: H("#004A33"), titleText: H("#E8F5E0"),
            display: H("#001A10"), displayText: H("#00FF00"), displayDim: H("#00FF00").Mixed(H("#001A10"), 0.78),
            button: H("#C0C0C0"), buttonText: H("#103020"), accent: H("#FFD24A"),
            listText: H("#00FF00"), listCurrent: H("#FFFF00"), listBackground: H("#008080"), listSelected: H("#007070"),
            vis: V("#000000", "#008080", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#000000", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#00C0C0", "#008080")
        );
        public static readonly Theme NucleoSilver = new Theme(
            name: "뉴클레오 실버", inspiredBy: "Nucleo NLog v1.02",
            body: H("#C7C1B8"), bodyLight: H("#EDEBE8"), bodyDark: H("#948C82"),
            titleActive: H("#F5DEB6"), titleInactive: H("#DCD8D3"), titleText: H("#56391D"),
            display: H("#F4E6C0"), displayText: H("#56391D"), displayDim: H("#56391D").Mixed(H("#F4E6C0"), 0.78),
            button: H("#DCD8D3"), buttonText: H("#3A3530"), accent: H("#A28757"),
            listText: H("#A28757"), listCurrent: H("#56391D"), listBackground: H("#F4D9A9"), listSelected: H("#E5C792"),
            vis: V("#F4D9A9", "#F4D9A9", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#A28757", "#DAC090", "#D0B585", "#C3A878", "#AF9565", "#A28757", "#BEA373")
        );
        public static readonly Theme Aqua = new Theme(
            name: "아쿠아", inspiredBy: "Mac OS X",
            body: H("#ECECEC"), bodyLight: H("#FFFFFF"), bodyDark: H("#A8A8A8"),
            titleActive: H("#D6D6D6"), titleInactive: H("#E8E8E8"), titleText: H("#2A2A2A"),
            display: H("#000000"), displayText: H("#E6E6E6"), displayDim: H("#E6E6E6").Mixed(H("#000000"), 0.78),
            button: H("#F8F8F8"), buttonText: H("#2A2A2A"), accent: H("#3A8EF6"),
            listText: H("#E6E6E6"), listCurrent: H("#84CBFC"), listBackground: H("#000000"), listSelected: H("#646464"),
            vis: V("#7C7C7C", "#000000", "#737373", "#848484", "#939393", "#A2A2A2", "#B1B1B1", "#C0C0C0", "#CECECE", "#D7D7D7", "#E0E0E0", "#E0E0E0", "#D2D2D2", "#C3C3C3", "#B4B4B4", "#A5A5A5", "#7C7C7C", "#737373", "#696969", "#E0E0E0", "#E0E0E0", "#E0E0E0", "#E0E0E0", "#84CBFC")
        );
        public static readonly System.Collections.Generic.IReadOnlyList<Theme> BuiltIns = new[] { Base291, Bento, Nucleo, Winamp3, Darkamp, Zelda, Deusex, Microchip, NucleoSilver, Aqua };
    }
}
