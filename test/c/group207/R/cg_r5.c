int printf(const char *, ...); int gx;
unsigned long long g0 = __builtin_bswap16(0x1234);
unsigned long long g1 = __builtin_bswap32(0x12345678);
unsigned long long g2 = __builtin_bswap64(0x123456789abcdef0ull);
unsigned long long g3 = __builtin_bitreverse8(0x13);
unsigned long long g4 = __builtin_bitreverse16(0x1234);
unsigned long long g5 = __builtin_bitreverse32(0x12345678);
unsigned long long g6 = __builtin_bitreverse64(0x123456789abcdef0ull);
unsigned long long g7 = __builtin_rotateleft8(0x81, 1);
unsigned long long g8 = __builtin_rotateleft16(0x8001, 4);
unsigned long long g9 = __builtin_rotateleft32(0x80000001u, 4);
unsigned long long g10 = __builtin_rotateleft64(0x8000000000000001ull, 4);
unsigned long long g11 = __builtin_rotateright8(0x81, 1);
unsigned long long g12 = __builtin_rotateright16(0x8001, 4);
unsigned long long g13 = __builtin_rotateright32(0x80000001u, 4);
unsigned long long g14 = __builtin_rotateright64(0x8000000000000001ull, 4);
unsigned long long g15 = __builtin_abs(-3);
unsigned long long g16 = __builtin_labs(-3L);
unsigned long long g17 = __builtin_llabs(-3LL);
unsigned long long g18 = __builtin_expect(5, 1);
unsigned long long g19 = __builtin_expect_with_probability(5, 1, 0.5);
unsigned long long g20 = __builtin_isnan(1.0);
unsigned long long g21 = __builtin_isnan(__builtin_nan(""));
unsigned long long g22 = __builtin_isinf(__builtin_inf());
unsigned long long g23 = __builtin_isinf_sign(-__builtin_inf());
unsigned long long g24 = __builtin_isfinite(1.0);
unsigned long long g25 = __builtin_isnormal(1.0);
unsigned long long g26 = __builtin_signbit(-1.0);
unsigned long long g27 = __builtin_signbitf(-1.0f);
unsigned long long g28 = __builtin_signbitl(-1.0L);
unsigned long long g29 = __builtin_isgreater(2.0, 1.0);
unsigned long long g30 = __builtin_isless(2.0, 1.0);
unsigned long long g31 = __builtin_isunordered(2.0, 1.0);
unsigned long long g32 = __builtin_islessgreater(2.0, 1.0);
unsigned long long g33 = __builtin_isgreaterequal(2.0, 2.0);
unsigned long long g34 = __builtin_islessequal(2.0, 2.0);
unsigned long long g35 = __builtin_fpclassify(1, 2, 3, 4, 5, 1.0);
unsigned long long g36 = __builtin_ffs(8);
unsigned long long g37 = __builtin_ffsl(8);
unsigned long long g38 = __builtin_ffsll(8);
unsigned long long g39 = __builtin_clrsb(1);
unsigned long long g40 = __builtin_clrsbl(1);
unsigned long long g41 = __builtin_clrsbll(1);
unsigned long long g42 = __builtin_popcount(7);
unsigned long long g43 = __builtin_popcountl(7);
unsigned long long g44 = __builtin_popcountll(7);
unsigned long long g45 = __builtin_parity(7);
unsigned long long g46 = __builtin_parityl(7);
unsigned long long g47 = __builtin_parityll(7);
unsigned long long g48 = __builtin_clz(1);
unsigned long long g49 = __builtin_clzl(1);
unsigned long long g50 = __builtin_clzll(1);
unsigned long long g51 = __builtin_clzs(1);
unsigned long long g52 = __builtin_ctz(8);
unsigned long long g53 = __builtin_ctzl(8);
unsigned long long g54 = __builtin_ctzll(8);
unsigned long long g55 = __builtin_ctzs(8);
unsigned long long g56 = __builtin_clzg(1u);
unsigned long long g57 = __builtin_ctzg(8u);
unsigned long long g58 = __builtin_popcountg(7u);
unsigned long long g59 = __builtin_clzg(0u, 40);
unsigned long long g60 = __builtin_strlen("abc");
unsigned long long g61 = __builtin_memcmp("abc", "abd", 3);
unsigned long long g62 = __builtin_strcmp("abc", "abd");
unsigned long long g63 = __builtin_strncmp("abc", "abd", 2);
unsigned long long g64 = __builtin_constant_p(3);
unsigned long long g65 = __builtin_types_compatible_p(int, long);
unsigned long long g66 = __builtin_choose_expr(1, 3, 4);
unsigned long long g67 = __builtin_isfpclass(1.0, 0x100);
unsigned long long g68 = __builtin_issubnormal(1.0);
unsigned long long g69 = __builtin_iszero(0.0);
unsigned long long g70 = __builtin_issignaling(1.0);
unsigned long long g71 = __builtin_elementwise_max(3, 5);
unsigned long long g72 = __builtin_elementwise_min(3, 5);
unsigned long long g73 = __builtin_elementwise_abs(-3);
unsigned long long g74 = __builtin_elementwise_popcount(7u);
unsigned long long g75 = __builtin_elementwise_bitreverse(1u);
unsigned long long g76 = __builtin_elementwise_add_sat(2147483647, 1);
unsigned long long g77 = __builtin_elementwise_sub_sat(-2147483647 - 1, 1);
unsigned long long g78 = __builtin_classify_type(1.5);
unsigned long long g79 = __builtin_is_aligned(8, 4);
unsigned long long g80 = __builtin_align_up(9, 4);
unsigned long long g81 = __builtin_align_down(9, 4);
unsigned long long g82 = __builtin_addressof(gx) == &gx;
unsigned long long g83 = __builtin_assume_aligned(&gx, 4) == &gx;
unsigned long long g84 = __builtin_launder(&gx) == &gx;
unsigned long long g85 = __builtin_LINE();
unsigned long long g86 = __builtin_COLUMN();
double g87 = __builtin_fabs(-2.0);
double g88 = __builtin_fabsf(-2.0f);
double g89 = __builtin_fabsl(-2.0L);
double g90 = __builtin_copysign(2.0, -1.0);
double g91 = __builtin_copysignf(2.0f, -1.0f);
double g92 = __builtin_copysignl(2.0L, -1.0L);
double g93 = __builtin_fmax(1.0, 2.0);
double g94 = __builtin_fmin(1.0, 2.0);
double g95 = __builtin_fmaxf(1.0f, 2.0f);
double g96 = __builtin_fminf(1.0f, 2.0f);
double g97 = __builtin_fmaxl(1.0L, 2.0L);
double g98 = __builtin_fmaximum_num(1.0, 2.0);
double g99 = __builtin_fminimum_num(1.0, 2.0);
double g100 = __builtin_inf();
double g101 = __builtin_inff();
double g102 = __builtin_huge_val();
double g103 = __builtin_huge_valf();
double g104 = __builtin_elementwise_abs(-1.5);
double g105 = __builtin_nan("") == 0;
enum {
  E0 = (int)(__builtin_bswap16(0x1234) & 0x7fffffff),
  E1 = (int)(__builtin_bswap32(0x12345678) & 0x7fffffff),
  E2 = (int)(__builtin_bswap64(0x123456789abcdef0ull) & 0x7fffffff),
  E3 = (int)(__builtin_bitreverse8(0x13) & 0x7fffffff),
  E4 = (int)(__builtin_bitreverse16(0x1234) & 0x7fffffff),
  E5 = (int)(__builtin_bitreverse32(0x12345678) & 0x7fffffff),
  E6 = (int)(__builtin_bitreverse64(0x123456789abcdef0ull) & 0x7fffffff),
  E7 = (int)(__builtin_rotateleft8(0x81, 1) & 0x7fffffff),
  E8 = (int)(__builtin_rotateleft16(0x8001, 4) & 0x7fffffff),
  E9 = (int)(__builtin_rotateleft32(0x80000001u, 4) & 0x7fffffff),
  E10 = (int)(__builtin_rotateleft64(0x8000000000000001ull, 4) & 0x7fffffff),
  E11 = (int)(__builtin_rotateright8(0x81, 1) & 0x7fffffff),
  E12 = (int)(__builtin_rotateright16(0x8001, 4) & 0x7fffffff),
  E13 = (int)(__builtin_rotateright32(0x80000001u, 4) & 0x7fffffff),
  E14 = (int)(__builtin_rotateright64(0x8000000000000001ull, 4) & 0x7fffffff),
  E15 = (int)(__builtin_abs(-3) & 0x7fffffff),
  E16 = (int)(__builtin_labs(-3L) & 0x7fffffff),
  E17 = (int)(__builtin_llabs(-3LL) & 0x7fffffff),
  E18 = (int)(__builtin_expect(5, 1) & 0x7fffffff),
  E19 = (int)(__builtin_expect_with_probability(5, 1, 0.5) & 0x7fffffff),
  E20 = (int)(__builtin_isnan(1.0) & 0x7fffffff),
  E21 = (int)(__builtin_isnan(__builtin_nan("")) & 0x7fffffff),
  E22 = (int)(__builtin_isinf(__builtin_inf()) & 0x7fffffff),
  E23 = (int)(__builtin_isinf_sign(-__builtin_inf()) & 0x7fffffff),
  E24 = (int)(__builtin_isfinite(1.0) & 0x7fffffff),
  E25 = (int)(__builtin_isnormal(1.0) & 0x7fffffff),
  E26 = (int)(__builtin_signbit(-1.0) & 0x7fffffff),
  E27 = (int)(__builtin_signbitf(-1.0f) & 0x7fffffff),
  E28 = (int)(__builtin_signbitl(-1.0L) & 0x7fffffff),
  E29 = (int)(__builtin_isgreater(2.0, 1.0) & 0x7fffffff),
  E30 = (int)(__builtin_isless(2.0, 1.0) & 0x7fffffff),
  E31 = (int)(__builtin_isunordered(2.0, 1.0) & 0x7fffffff),
  E32 = (int)(__builtin_islessgreater(2.0, 1.0) & 0x7fffffff),
  E33 = (int)(__builtin_isgreaterequal(2.0, 2.0) & 0x7fffffff),
  E34 = (int)(__builtin_islessequal(2.0, 2.0) & 0x7fffffff),
  E35 = (int)(__builtin_fpclassify(1, 2, 3, 4, 5, 1.0) & 0x7fffffff),
  E36 = (int)(__builtin_ffs(8) & 0x7fffffff),
  E37 = (int)(__builtin_ffsl(8) & 0x7fffffff),
  E38 = (int)(__builtin_ffsll(8) & 0x7fffffff),
  E39 = (int)(__builtin_clrsb(1) & 0x7fffffff),
  E40 = (int)(__builtin_clrsbl(1) & 0x7fffffff),
  E41 = (int)(__builtin_clrsbll(1) & 0x7fffffff),
  E42 = (int)(__builtin_popcount(7) & 0x7fffffff),
  E43 = (int)(__builtin_popcountl(7) & 0x7fffffff),
  E44 = (int)(__builtin_popcountll(7) & 0x7fffffff),
  E45 = (int)(__builtin_parity(7) & 0x7fffffff),
  E46 = (int)(__builtin_parityl(7) & 0x7fffffff),
  E47 = (int)(__builtin_parityll(7) & 0x7fffffff),
  E48 = (int)(__builtin_clz(1) & 0x7fffffff),
  E49 = (int)(__builtin_clzl(1) & 0x7fffffff),
  E50 = (int)(__builtin_clzll(1) & 0x7fffffff),
  E51 = (int)(__builtin_clzs(1) & 0x7fffffff),
  E52 = (int)(__builtin_ctz(8) & 0x7fffffff),
  E53 = (int)(__builtin_ctzl(8) & 0x7fffffff),
  E54 = (int)(__builtin_ctzll(8) & 0x7fffffff),
  E55 = (int)(__builtin_ctzs(8) & 0x7fffffff),
  E56 = (int)(__builtin_clzg(1u) & 0x7fffffff),
  E57 = (int)(__builtin_ctzg(8u) & 0x7fffffff),
  E58 = (int)(__builtin_popcountg(7u) & 0x7fffffff),
  E59 = (int)(__builtin_clzg(0u, 40) & 0x7fffffff),
  E60 = (int)(__builtin_strlen("abc") & 0x7fffffff),
  E61 = (int)(__builtin_memcmp("abc", "abd", 3) & 0x7fffffff),
  E62 = (int)(__builtin_strcmp("abc", "abd") & 0x7fffffff),
  E63 = (int)(__builtin_strncmp("abc", "abd", 2) & 0x7fffffff),
  E64 = (int)(__builtin_constant_p(3) & 0x7fffffff),
  E65 = (int)(__builtin_types_compatible_p(int, long) & 0x7fffffff),
  E66 = (int)(__builtin_choose_expr(1, 3, 4) & 0x7fffffff),
  E68 = (int)(__builtin_issubnormal(1.0) & 0x7fffffff),
  E69 = (int)(__builtin_iszero(0.0) & 0x7fffffff),
  E70 = (int)(__builtin_issignaling(1.0) & 0x7fffffff),
  E71 = (int)(__builtin_elementwise_max(3, 5) & 0x7fffffff),
  E72 = (int)(__builtin_elementwise_min(3, 5) & 0x7fffffff),
  E73 = (int)(__builtin_elementwise_abs(-3) & 0x7fffffff),
  E74 = (int)(__builtin_elementwise_popcount(7u) & 0x7fffffff),
  E75 = (int)(__builtin_elementwise_bitreverse(1u) & 0x7fffffff),
  E76 = (int)(__builtin_elementwise_add_sat(2147483647, 1) & 0x7fffffff),
  E77 = (int)(__builtin_elementwise_sub_sat(-2147483647 - 1, 1) & 0x7fffffff),
  E78 = (int)(__builtin_classify_type(1.5) & 0x7fffffff),
  E79 = (int)(__builtin_is_aligned(8, 4) & 0x7fffffff),
  E80 = (int)(__builtin_align_up(9, 4) & 0x7fffffff),
  E81 = (int)(__builtin_align_down(9, 4) & 0x7fffffff),
  E82 = (int)(__builtin_LINE() & 0x7fffffff),
  E83 = (int)(__builtin_COLUMN() & 0x7fffffff),
};
int main(void) {
  printf("0: %llx\n", g0);
  printf("1: %llx\n", g1);
  printf("2: %llx\n", g2);
  printf("3: %llx\n", g3);
  printf("4: %llx\n", g4);
  printf("5: %llx\n", g5);
  printf("6: %llx\n", g6);
  printf("7: %llx\n", g7);
  printf("8: %llx\n", g8);
  printf("9: %llx\n", g9);
  printf("10: %llx\n", g10);
  printf("11: %llx\n", g11);
  printf("12: %llx\n", g12);
  printf("13: %llx\n", g13);
  printf("14: %llx\n", g14);
  printf("15: %llx\n", g15);
  printf("16: %llx\n", g16);
  printf("17: %llx\n", g17);
  printf("18: %llx\n", g18);
  printf("19: %llx\n", g19);
  printf("20: %llx\n", g20);
  printf("21: %llx\n", g21);
  printf("22: %llx\n", g22);
  printf("23: %llx\n", g23);
  printf("24: %llx\n", g24);
  printf("25: %llx\n", g25);
  printf("26: %llx\n", g26);
  printf("27: %llx\n", g27);
  printf("28: %llx\n", g28);
  printf("29: %llx\n", g29);
  printf("30: %llx\n", g30);
  printf("31: %llx\n", g31);
  printf("32: %llx\n", g32);
  printf("33: %llx\n", g33);
  printf("34: %llx\n", g34);
  printf("35: %llx\n", g35);
  printf("36: %llx\n", g36);
  printf("37: %llx\n", g37);
  printf("38: %llx\n", g38);
  printf("39: %llx\n", g39);
  printf("40: %llx\n", g40);
  printf("41: %llx\n", g41);
  printf("42: %llx\n", g42);
  printf("43: %llx\n", g43);
  printf("44: %llx\n", g44);
  printf("45: %llx\n", g45);
  printf("46: %llx\n", g46);
  printf("47: %llx\n", g47);
  printf("48: %llx\n", g48);
  printf("49: %llx\n", g49);
  printf("50: %llx\n", g50);
  printf("51: %llx\n", g51);
  printf("52: %llx\n", g52);
  printf("53: %llx\n", g53);
  printf("54: %llx\n", g54);
  printf("55: %llx\n", g55);
  printf("56: %llx\n", g56);
  printf("57: %llx\n", g57);
  printf("58: %llx\n", g58);
  printf("59: %llx\n", g59);
  printf("60: %llx\n", g60);
  printf("61: %llx\n", g61);
  printf("62: %llx\n", g62);
  printf("63: %llx\n", g63);
  printf("64: %llx\n", g64);
  printf("65: %llx\n", g65);
  printf("66: %llx\n", g66);
  printf("67: %llx\n", g67);
  printf("68: %llx\n", g68);
  printf("69: %llx\n", g69);
  printf("70: %llx\n", g70);
  printf("71: %llx\n", g71);
  printf("72: %llx\n", g72);
  printf("73: %llx\n", g73);
  printf("74: %llx\n", g74);
  printf("75: %llx\n", g75);
  printf("76: %llx\n", g76);
  printf("77: %llx\n", g77);
  printf("78: %llx\n", g78);
  printf("79: %llx\n", g79);
  printf("80: %llx\n", g80);
  printf("81: %llx\n", g81);
  printf("82: %llx\n", g82);
  printf("83: %llx\n", g83);
  printf("84: %llx\n", g84);
  printf("85: %llx\n", g85);
  printf("86: %llx\n", g86);
  printf("87: %a\n", g87);
  printf("88: %a\n", g88);
  printf("89: %a\n", g89);
  printf("90: %a\n", g90);
  printf("91: %a\n", g91);
  printf("92: %a\n", g92);
  printf("93: %a\n", g93);
  printf("94: %a\n", g94);
  printf("95: %a\n", g95);
  printf("96: %a\n", g96);
  printf("97: %a\n", g97);
  printf("98: %a\n", g98);
  printf("99: %a\n", g99);
  printf("100: %a\n", g100);
  printf("101: %a\n", g101);
  printf("102: %a\n", g102);
  printf("103: %a\n", g103);
  printf("104: %a\n", g104);
  printf("105: %a\n", g105);
  printf("%d\n", E0 * 1 ^ E1 * 2 ^ E2 * 3 ^ E3 * 4 ^ E4 * 5 ^ E5 * 6 ^ E6 * 7 ^ E7 * 8 ^ E8 * 9 ^ E9 * 10 ^ E10 * 11 ^ E11 * 12 ^ E12 * 13 ^ E13 * 14 ^ E14 * 15 ^ E15 * 16 ^ E16 * 17 ^ E17 * 18 ^ E18 * 19 ^ E19 * 20 ^ E20 * 21 ^ E21 * 22 ^ E22 * 23 ^ E23 * 24 ^ E24 * 25 ^ E25 * 26 ^ E26 * 27 ^ E27 * 28 ^ E28 * 29 ^ E29 * 30 ^ E30 * 31 ^ E31 * 32 ^ E32 * 33 ^ E33 * 34 ^ E34 * 35 ^ E35 * 36 ^ E36 * 37 ^ E37 * 38 ^ E38 * 39 ^ E39 * 40 ^ E40 * 41 ^ E41 * 42 ^ E42 * 43 ^ E43 * 44 ^ E44 * 45 ^ E45 * 46 ^ E46 * 47 ^ E47 * 48 ^ E48 * 49 ^ E49 * 50 ^ E50 * 51 ^ E51 * 52 ^ E52 * 53 ^ E53 * 54 ^ E54 * 55 ^ E55 * 56 ^ E56 * 57 ^ E57 * 58 ^ E58 * 59 ^ E59 * 60 ^ E60 * 61 ^ E61 * 62 ^ E62 * 63 ^ E63 * 64 ^ E64 * 65 ^ E65 * 66 ^ E66 * 67 ^ E68 * 69 ^ E69 * 70 ^ E70 * 71 ^ E71 * 72 ^ E72 * 73 ^ E73 * 74 ^ E74 * 75 ^ E75 * 76 ^ E76 * 77 ^ E77 * 78 ^ E78 * 79 ^ E79 * 80 ^ E80 * 81 ^ E81 * 82 ^ E82 * 83 ^ E83 * 84);
  return 0; }
