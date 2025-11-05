// twiddle_rom.v
// Twiddle factors for Kyber NTT
// ω = 17, q = 3329, n = 256

module twiddle_rom(
    input [6:0] addr,
    output reg [11:0] twiddle
);

    // 每项注释包含：addr、br(k)、指数 exp=br(k)+1
    always @(*) begin
        case(addr)
            7'd  0: twiddle = 12'd  17; // addr=  0, br=  0, exp=  1
            7'd  1: twiddle = 12'd2761; // addr=  1, br= 64, exp= 65
            7'd  2: twiddle = 12'd 583; // addr=  2, br= 32, exp= 33
            7'd  3: twiddle = 12'd2649; // addr=  3, br= 96, exp= 97
            7'd  4: twiddle = 12'd1637; // addr=  4, br= 16, exp= 17
            7'd  5: twiddle = 12'd 723; // addr=  5, br= 80, exp= 81
            7'd  6: twiddle = 12'd2288; // addr=  6, br= 48, exp= 49
            7'd  7: twiddle = 12'd1100; // addr=  7, br=112, exp=113
            7'd  8: twiddle = 12'd1409; // addr=  8, br=  8, exp=  9
            7'd  9: twiddle = 12'd2662; // addr=  9, br= 72, exp= 73
            7'd 10: twiddle = 12'd3281; // addr= 10, br= 40, exp= 41
            7'd 11: twiddle = 12'd 233; // addr= 11, br=104, exp=105
            7'd 12: twiddle = 12'd 756; // addr= 12, br= 24, exp= 25
            7'd 13: twiddle = 12'd2156; // addr= 13, br= 88, exp= 89
            7'd 14: twiddle = 12'd3015; // addr= 14, br= 56, exp= 57
            7'd 15: twiddle = 12'd3050; // addr= 15, br=120, exp=121
            7'd 16: twiddle = 12'd1703; // addr= 16, br=  4, exp=  5
            7'd 17: twiddle = 12'd1651; // addr= 17, br= 68, exp= 69
            7'd 18: twiddle = 12'd2789; // addr= 18, br= 36, exp= 37
            7'd 19: twiddle = 12'd1789; // addr= 19, br=100, exp=101
            7'd 20: twiddle = 12'd1847; // addr= 20, br= 20, exp= 21
            7'd 21: twiddle = 12'd 952; // addr= 21, br= 84, exp= 85
            7'd 22: twiddle = 12'd1461; // addr= 22, br= 52, exp= 53
            7'd 23: twiddle = 12'd2687; // addr= 23, br=116, exp=117
            7'd 24: twiddle = 12'd 939; // addr= 24, br= 12, exp= 13
            7'd 25: twiddle = 12'd2308; // addr= 25, br= 76, exp= 77
            7'd 26: twiddle = 12'd2437; // addr= 26, br= 44, exp= 45
            7'd 27: twiddle = 12'd2388; // addr= 27, br=108, exp=109
            7'd 28: twiddle = 12'd 733; // addr= 28, br= 28, exp= 29
            7'd 29: twiddle = 12'd2337; // addr= 29, br= 92, exp= 93
            7'd 30: twiddle = 12'd 268; // addr= 30, br= 60, exp= 61
            7'd 31: twiddle = 12'd 641; // addr= 31, br=124, exp=125
            7'd 32: twiddle = 12'd1584; // addr= 32, br=  2, exp=  3
            7'd 33: twiddle = 12'd2298; // addr= 33, br= 66, exp= 67
            7'd 34: twiddle = 12'd2037; // addr= 34, br= 34, exp= 35
            7'd 35: twiddle = 12'd3220; // addr= 35, br= 98, exp= 99
            7'd 36: twiddle = 12'd 375; // addr= 36, br= 18, exp= 19
            7'd 37: twiddle = 12'd2549; // addr= 37, br= 82, exp= 83
            7'd 38: twiddle = 12'd2090; // addr= 38, br= 50, exp= 51
            7'd 39: twiddle = 12'd1645; // addr= 39, br=114, exp=115
            7'd 40: twiddle = 12'd1063; // addr= 40, br= 10, exp= 11
            7'd 41: twiddle = 12'd 319; // addr= 41, br= 74, exp= 75
            7'd 42: twiddle = 12'd2773; // addr= 42, br= 42, exp= 43
            7'd 43: twiddle = 12'd 757; // addr= 43, br=106, exp=107
            7'd 44: twiddle = 12'd2099; // addr= 44, br= 26, exp= 27
            7'd 45: twiddle = 12'd 561; // addr= 45, br= 90, exp= 91
            7'd 46: twiddle = 12'd2466; // addr= 46, br= 58, exp= 59
            7'd 47: twiddle = 12'd2594; // addr= 47, br=122, exp=123
            7'd 48: twiddle = 12'd2804; // addr= 48, br=  6, exp=  7
            7'd 49: twiddle = 12'd1092; // addr= 49, br= 70, exp= 71
            7'd 50: twiddle = 12'd 403; // addr= 50, br= 38, exp= 39
            7'd 51: twiddle = 12'd1026; // addr= 51, br=102, exp=103
            7'd 52: twiddle = 12'd1143; // addr= 52, br= 22, exp= 23
            7'd 53: twiddle = 12'd2150; // addr= 53, br= 86, exp= 87
            7'd 54: twiddle = 12'd2775; // addr= 54, br= 54, exp= 55
            7'd 55: twiddle = 12'd 886; // addr= 55, br=118, exp=119
            7'd 56: twiddle = 12'd1722; // addr= 56, br= 14, exp= 15
            7'd 57: twiddle = 12'd1212; // addr= 57, br= 78, exp= 79
            7'd 58: twiddle = 12'd1874; // addr= 58, br= 46, exp= 47
            7'd 59: twiddle = 12'd1029; // addr= 59, br=110, exp=111
            7'd 60: twiddle = 12'd2110; // addr= 60, br= 30, exp= 31
            7'd 61: twiddle = 12'd2935; // addr= 61, br= 94, exp= 95
            7'd 62: twiddle = 12'd 885; // addr= 62, br= 62, exp= 63
            7'd 63: twiddle = 12'd2154; // addr= 63, br=126, exp=127
            7'd 64: twiddle = 12'd 289; // addr= 64, br=  1, exp=  2
            7'd 65: twiddle = 12'd 331; // addr= 65, br= 65, exp= 66
            7'd 66: twiddle = 12'd3253; // addr= 66, br= 33, exp= 34
            7'd 67: twiddle = 12'd1756; // addr= 67, br= 97, exp= 98
            7'd 68: twiddle = 12'd1197; // addr= 68, br= 17, exp= 18
            7'd 69: twiddle = 12'd2304; // addr= 69, br= 81, exp= 82
            7'd 70: twiddle = 12'd2277; // addr= 70, br= 49, exp= 50
            7'd 71: twiddle = 12'd2055; // addr= 71, br=113, exp=114
            7'd 72: twiddle = 12'd 650; // addr= 72, br=  9, exp= 10
            7'd 73: twiddle = 12'd1977; // addr= 73, br= 73, exp= 74
            7'd 74: twiddle = 12'd2513; // addr= 74, br= 41, exp= 42
            7'd 75: twiddle = 12'd 632; // addr= 75, br=105, exp=106
            7'd 76: twiddle = 12'd2865; // addr= 76, br= 25, exp= 26
            7'd 77: twiddle = 12'd  33; // addr= 77, br= 89, exp= 90
            7'd 78: twiddle = 12'd1320; // addr= 78, br= 57, exp= 58
            7'd 79: twiddle = 12'd1915; // addr= 79, br=121, exp=122
            7'd 80: twiddle = 12'd2319; // addr= 80, br=  5, exp=  6
            7'd 81: twiddle = 12'd1435; // addr= 81, br= 69, exp= 70
            7'd 82: twiddle = 12'd 807; // addr= 82, br= 37, exp= 38
            7'd 83: twiddle = 12'd 452; // addr= 83, br=101, exp=102
            7'd 84: twiddle = 12'd1438; // addr= 84, br= 21, exp= 22
            7'd 85: twiddle = 12'd2868; // addr= 85, br= 85, exp= 86
            7'd 86: twiddle = 12'd1534; // addr= 86, br= 53, exp= 54
            7'd 87: twiddle = 12'd2402; // addr= 87, br=117, exp=118
            7'd 88: twiddle = 12'd2647; // addr= 88, br= 13, exp= 14
            7'd 89: twiddle = 12'd2617; // addr= 89, br= 77, exp= 78
            7'd 90: twiddle = 12'd1481; // addr= 90, br= 45, exp= 46
            7'd 91: twiddle = 12'd 648; // addr= 91, br=109, exp=110
            7'd 92: twiddle = 12'd2474; // addr= 92, br= 29, exp= 30
            7'd 93: twiddle = 12'd3110; // addr= 93, br= 93, exp= 94
            7'd 94: twiddle = 12'd1227; // addr= 94, br= 61, exp= 62
            7'd 95: twiddle = 12'd 910; // addr= 95, br=125, exp=126
            7'd 96: twiddle = 12'd 296; // addr= 96, br=  3, exp=  4
            7'd 97: twiddle = 12'd2447; // addr= 97, br= 67, exp= 68
            7'd 98: twiddle = 12'd1339; // addr= 98, br= 35, exp= 36
            7'd 99: twiddle = 12'd1476; // addr= 99, br= 99, exp=100
            7'd100: twiddle = 12'd3046; // addr=100, br= 19, exp= 20
            7'd101: twiddle = 12'd  56; // addr=101, br= 83, exp= 84
            7'd102: twiddle = 12'd2240; // addr=102, br= 51, exp= 52
            7'd103: twiddle = 12'd1333; // addr=103, br=115, exp=116
            7'd104: twiddle = 12'd1426; // addr=104, br= 11, exp= 12
            7'd105: twiddle = 12'd2094; // addr=105, br= 75, exp= 76
            7'd106: twiddle = 12'd 535; // addr=106, br= 43, exp= 44
            7'd107: twiddle = 12'd2882; // addr=107, br=107, exp=108
            7'd108: twiddle = 12'd2393; // addr=108, br= 27, exp= 28
            7'd109: twiddle = 12'd2879; // addr=109, br= 91, exp= 92
            7'd110: twiddle = 12'd1974; // addr=110, br= 59, exp= 60
            7'd111: twiddle = 12'd 821; // addr=111, br=123, exp=124
            7'd112: twiddle = 12'd1062; // addr=112, br=  7, exp=  8
            7'd113: twiddle = 12'd1919; // addr=113, br= 71, exp= 72
            7'd114: twiddle = 12'd 193; // addr=114, br= 39, exp= 40
            7'd115: twiddle = 12'd 797; // addr=115, br=103, exp=104
            7'd116: twiddle = 12'd2786; // addr=116, br= 23, exp= 24
            7'd117: twiddle = 12'd3260; // addr=117, br= 87, exp= 88
            7'd118: twiddle = 12'd 569; // addr=118, br= 55, exp= 56
            7'd119: twiddle = 12'd1746; // addr=119, br=119, exp=120
            7'd120: twiddle = 12'd2642; // addr=120, br= 15, exp= 16
            7'd121: twiddle = 12'd 630; // addr=121, br= 79, exp= 80
            7'd122: twiddle = 12'd1897; // addr=122, br= 47, exp= 48
            7'd123: twiddle = 12'd 848; // addr=123, br=111, exp=112
            7'd124: twiddle = 12'd2580; // addr=124, br= 31, exp= 32
            7'd125: twiddle = 12'd3289; // addr=125, br= 95, exp= 96
            7'd126: twiddle = 12'd1729; // addr=126, br= 63, exp= 64
            7'd127: twiddle = 12'd3328; // addr=127, br=127, exp=128
            default: twiddle = 12'd1;
        endcase
    end
endmodule
