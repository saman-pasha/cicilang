#define M 32768
enum { EN = 32768 };
void f0(int x) { short s = 32768; s = 32768; }
void f1(int x) { short s = 0x8000; s = 0x8000; }
void f2(int x) { short s = 0100000; s = 0100000; }
void f3(int x) { short s = 0b1000000000000000; s = 0b1000000000000000; }
void f4(int x) { short s = (32768); s = (32768); }
void f5(int x) { short s = (0x8000); s = (0x8000); }
void f6(int x) { short s = 30000 + 2768; s = 30000 + 2768; }
void f7(int x) { short s = 0x7fff + 1; s = 0x7fff + 1; }
void f8(int x) { short s = 0x4000 << 1; s = 0x4000 << 1; }
void f9(int x) { short s = -(-32768); s = -(-32768); }
void f10(int x) { short s = M; s = M; }
void f11(int x) { short s = M + 0; s = M + 0; }
void f13(int x) { short s = 'a' * 400; s = 'a' * 400; }
void f14(int x) { short s = x ? 32768 : 1; s = x ? 32768 : 1; }
void f15(int x) { short s = (x, 32768); s = (x, 32768); }
void f16(int x) { short s = (1 ? 32768 : 2); s = (1 ? 32768 : 2); }
void f17(int x) { short s = ~-32769; s = ~-32769; }
void f18(int x) { short s = 32768l; s = 32768l; }
void f19(int x) { short s = 0x8000l; s = 0x8000l; }
void f20(int x) { short s = 0x18000; s = 0x18000; }
void f21(int x) { short s = 98304; s = 98304; }
void f22(int x) { short s = (int)32768; s = (int)32768; }
void f23(int x) { short s = (int)32768u; s = (int)32768u; }
void f24(int x) { short s = (unsigned)32768; s = (unsigned)32768; }
void f25(int x) { short s = (unsigned short)32768; s = (unsigned short)32768; }
void f26(int x) { short s = EN; s = EN; }
void f27(int x) { short s = sizeof(char[32768]); s = sizeof(char[32768]); }
void f28(int x) { short s = -32769; s = -32769; }
void f29(int x) { short s = x = 32768; s = x = 32768; }
void f30(int x) { short s = 0x8000 | 0; s = 0x8000 | 0; }
void f31(int x) { short s = 32768 | 0; s = 32768 | 0; }
void f32(int x) { short s = 0x8000 | 1; s = 0x8000 | 1; }
void f33(int x) { short s = x & 32768; s = x & 32768; }
void f34(int x) { short s = 0xffff; s = 0xffff; }
void f35(int x) { short s = 65535; s = 65535; }
void f36(int x) { short s = 65536; s = 65536; }
void f37(int x) { short s = 0x10000; s = 0x10000; }
void f38(int x) { short s = +32768; s = +32768; }
void f39(int x) { short s = +0x8000; s = +0x8000; }
void f40(int x) { short s = !0 + 32767; s = !0 + 32767; }
void f41(int x) { short s = -0x8000; s = -0x8000; }
void f42(int x) { short s = -0x8001; s = -0x8001; }
void f43(int x) { short s = x += 32768; s = x += 32768; }
void f44(int x) { short s = 0x8000 & 0xffff; s = 0x8000 & 0xffff; }
void f45(int x) { short s = -0x7fff - 2; s = -0x7fff - 2; }
void f46(int x) { short s = (long long)32768; s = (long long)32768; }
void f47(int x) { short s = 1 ? 0x8000 : 2; s = 1 ? 0x8000 : 2; }
void f48(int x) { short s = __SHRT_MAX__ + 1; s = __SHRT_MAX__ + 1; }
void f49(int x) { short s = _Generic(1, int: 32768); s = _Generic(1, int: 32768); }
