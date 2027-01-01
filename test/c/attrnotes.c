// clang's notes of an attribute's name that a macro is given: none of the macro that takes it where the word has no fix,
// each level's where it has clang's nearest name, and an argument that is a macro's name says that macro's first; a
// function-like macro's name that is given and called in the body: none of a word of no range, both of an unknown name
#define CC(n) __attribute__((n))
#define CD(n, t) __attribute__((n)) t
#define SC __attribute__((stdcall))
#define SN stdcall
#define FN zzqqfoo
#define TN noretrun
#define CN cold
#define OUT(x) CC(x)
#define W(d) d
CC(zzqqfoo) int x1;
CC(cold) int x2;
CC(stdcall) void x3(void);
CC(noretrun) void x4(void);
CD(stdcall, void) x5(void);
CD(cold, int) x6;
SC void x7(void);
__attribute__((SN)) void x8(void);
__attribute__((CN)) int x9;
CC(SN) void y1(void);
CC(FN) int y2;
CC(TN) void y3(void);
OUT(zzqqfoo) int y4;
OUT(cold) int y5;
OUT(noretrun) void y6(void);
W(__attribute__((cold)) int y7;)
W(__attribute__((zzqqfoo)) int y8;)
W(CC(cold) int y9;)
W(__attribute__((cold_)) int y10;)
#define AP2(f) f(1)
#define G2(x) __attribute__((cold))
#define G3(x) __attribute__((zzqqfoo))
#define G4(x) __attribute__((noretrun))
#define G5(x) __attribute__((device))
#define AP(f) f(cold)
AP2(G2) int z1;
AP(CC) int z2;
AP2(G3) int z3;
AP2(G4) void z4(void);
AP2(G5) int z5;
CC(device) int z6;
