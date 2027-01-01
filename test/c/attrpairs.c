// two attributes of one declaration that are not compatible (1.6.169): clang's error with the note at the other one, the
// second as it is written and the first by its name; a warning that drops one; a macro's names with their notes; each list
// of the declaration; a parameter's own pair; two declarations on one line, which are no pair
#define COLD __attribute__((cold))
#define HOT hot
#define BOTH __attribute__((hot, cold))
#define AT(x) __attribute__((x))
#define ID(x) x
#define TWO(a, b) __attribute__((a, b))
__attribute__((hot, cold)) void p1(void);
__attribute__((cold)) __attribute__((hot)) void p2(void);
__attribute__((hot)) void p3(void) __attribute__((cold));
__attribute__((__cold__, hot)) void p4(void);
__attribute__((hot, __cold__)) void p5(void);
__attribute__((always_inline, optnone)) void p6(void);
__attribute__((optnone, always_inline)) void p7(void);
__attribute__((cold, noinline, hot)) void p8(void);
__attribute__((cold, hot, cold)) void p9(void);
COLD __attribute__((HOT)) void p10(void);
__attribute__((HOT, cold)) void p11(void);
BOTH void p12(void);
AT(hot) AT(cold) void p13(void);
ID(__attribute__((hot, cold))) void p14(void);
TWO(hot, cold) void p15(void);
AT(hot) void p16(void) AT(cold);
__attribute__((ID(hot), ID(cold))) void p17(void);
void p18(void) __attribute__((cold)); void p19(void) __attribute__((hot));
__attribute__((hot)) int p20(int a) __attribute__((cold)) { return a; }
__attribute__((cold)) void p21(int a __attribute__((unused)), int b) __attribute__((hot));
__attribute__((cold(1), hot)) void p22(void);
__attribute__((unsed, cold, hot)) void p23(void);
int main(void) { return 0; }
