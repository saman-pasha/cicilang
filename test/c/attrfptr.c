__attribute__((cold)) int (*o1)(const char *, ...);
typedef __attribute__((cold)) int TF1(const char *, ...);
typedef __attribute__((cold)) int (*TP1)(int);
void g1(void) { __attribute__((cold)) int (*lp)(int) = 0; (void)lp; }
struct S1 { __attribute__((cold)) int (*mp)(int); };
__attribute__((hot)) int (*o2)(const char *, ...);
typedef __attribute__((hot)) int TF2(const char *, ...);
typedef __attribute__((hot)) int (*TP2)(int);
void g2(void) { __attribute__((hot)) int (*lp)(int) = 0; (void)lp; }
struct S2 { __attribute__((hot)) int (*mp)(int); };
__attribute__((noreturn)) int (*o3)(const char *, ...);
typedef __attribute__((noreturn)) int TF3(const char *, ...);
typedef __attribute__((noreturn)) int (*TP3)(int);
void g3(void) { __attribute__((noreturn)) int (*lp)(int) = 0; (void)lp; }
struct S3 { __attribute__((noreturn)) int (*mp)(int); };
__attribute__((noinline)) int (*o4)(const char *, ...);
typedef __attribute__((noinline)) int TF4(const char *, ...);
typedef __attribute__((noinline)) int (*TP4)(int);
void g4(void) { __attribute__((noinline)) int (*lp)(int) = 0; (void)lp; }
struct S4 { __attribute__((noinline)) int (*mp)(int); };
__attribute__((always_inline)) int (*o5)(const char *, ...);
typedef __attribute__((always_inline)) int TF5(const char *, ...);
typedef __attribute__((always_inline)) int (*TP5)(int);
void g5(void) { __attribute__((always_inline)) int (*lp)(int) = 0; (void)lp; }
struct S5 { __attribute__((always_inline)) int (*mp)(int); };
__attribute__((const)) int (*o6)(const char *, ...);
typedef __attribute__((const)) int TF6(const char *, ...);
typedef __attribute__((const)) int (*TP6)(int);
void g6(void) { __attribute__((const)) int (*lp)(int) = 0; (void)lp; }
struct S6 { __attribute__((const)) int (*mp)(int); };
__attribute__((pure)) int (*o7)(const char *, ...);
typedef __attribute__((pure)) int TF7(const char *, ...);
typedef __attribute__((pure)) int (*TP7)(int);
void g7(void) { __attribute__((pure)) int (*lp)(int) = 0; (void)lp; }
struct S7 { __attribute__((pure)) int (*mp)(int); };
__attribute__((malloc)) int (*o8)(const char *, ...);
typedef __attribute__((malloc)) int TF8(const char *, ...);
typedef __attribute__((malloc)) int (*TP8)(int);
void g8(void) { __attribute__((malloc)) int (*lp)(int) = 0; (void)lp; }
struct S8 { __attribute__((malloc)) int (*mp)(int); };
__attribute__((leaf)) int (*o9)(const char *, ...);
typedef __attribute__((leaf)) int TF9(const char *, ...);
typedef __attribute__((leaf)) int (*TP9)(int);
void g9(void) { __attribute__((leaf)) int (*lp)(int) = 0; (void)lp; }
struct S9 { __attribute__((leaf)) int (*mp)(int); };
__attribute__((returns_twice)) int (*o10)(const char *, ...);
typedef __attribute__((returns_twice)) int TF10(const char *, ...);
typedef __attribute__((returns_twice)) int (*TP10)(int);
void g10(void) { __attribute__((returns_twice)) int (*lp)(int) = 0; (void)lp; }
struct S10 { __attribute__((returns_twice)) int (*mp)(int); };
__attribute__((naked)) int (*o11)(const char *, ...);
typedef __attribute__((naked)) int TF11(const char *, ...);
typedef __attribute__((naked)) int (*TP11)(int);
void g11(void) { __attribute__((naked)) int (*lp)(int) = 0; (void)lp; }
struct S11 { __attribute__((naked)) int (*mp)(int); };
__attribute__((optnone)) int (*o12)(const char *, ...);
typedef __attribute__((optnone)) int TF12(const char *, ...);
typedef __attribute__((optnone)) int (*TP12)(int);
void g12(void) { __attribute__((optnone)) int (*lp)(int) = 0; (void)lp; }
struct S12 { __attribute__((optnone)) int (*mp)(int); };
__attribute__((noduplicate)) int (*o13)(const char *, ...);
typedef __attribute__((noduplicate)) int TF13(const char *, ...);
typedef __attribute__((noduplicate)) int (*TP13)(int);
void g13(void) { __attribute__((noduplicate)) int (*lp)(int) = 0; (void)lp; }
struct S13 { __attribute__((noduplicate)) int (*mp)(int); };
__attribute__((no_instrument_function)) int (*o14)(const char *, ...);
typedef __attribute__((no_instrument_function)) int TF14(const char *, ...);
typedef __attribute__((no_instrument_function)) int (*TP14)(int);
void g14(void) { __attribute__((no_instrument_function)) int (*lp)(int) = 0; (void)lp; }
struct S14 { __attribute__((no_instrument_function)) int (*mp)(int); };
__attribute__((nothrow)) int (*o15)(const char *, ...);
typedef __attribute__((nothrow)) int TF15(const char *, ...);
typedef __attribute__((nothrow)) int (*TP15)(int);
void g15(void) { __attribute__((nothrow)) int (*lp)(int) = 0; (void)lp; }
struct S15 { __attribute__((nothrow)) int (*mp)(int); };
__attribute__((warn_unused_result)) int (*o16)(const char *, ...);
typedef __attribute__((warn_unused_result)) int TF16(const char *, ...);
typedef __attribute__((warn_unused_result)) int (*TP16)(int);
void g16(void) { __attribute__((warn_unused_result)) int (*lp)(int) = 0; (void)lp; }
struct S16 { __attribute__((warn_unused_result)) int (*mp)(int); };
__attribute__((used)) int (*o17)(const char *, ...);
typedef __attribute__((used)) int TF17(const char *, ...);
typedef __attribute__((used)) int (*TP17)(int);
void g17(void) { __attribute__((used)) int (*lp)(int) = 0; (void)lp; }
struct S17 { __attribute__((used)) int (*mp)(int); };
__attribute__((regparm(2))) int (*o18)(const char *, ...);
typedef __attribute__((regparm(2))) int TF18(const char *, ...);
typedef __attribute__((regparm(2))) int (*TP18)(int);
void g18(void) { __attribute__((regparm(2))) int (*lp)(int) = 0; (void)lp; }
struct S18 { __attribute__((regparm(2))) int (*mp)(int); };
__attribute__((cdecl)) int (*o19)(const char *, ...);
typedef __attribute__((cdecl)) int TF19(const char *, ...);
typedef __attribute__((cdecl)) int (*TP19)(int);
void g19(void) { __attribute__((cdecl)) int (*lp)(int) = 0; (void)lp; }
struct S19 { __attribute__((cdecl)) int (*mp)(int); };
__attribute__((unused)) int (*o20)(const char *, ...);
typedef __attribute__((unused)) int TF20(const char *, ...);
typedef __attribute__((unused)) int (*TP20)(int);
void g20(void) { __attribute__((unused)) int (*lp)(int) = 0; (void)lp; }
struct S20 { __attribute__((unused)) int (*mp)(int); };
__attribute__((deprecated)) int (*o21)(const char *, ...);
typedef __attribute__((deprecated)) int TF21(const char *, ...);
typedef __attribute__((deprecated)) int (*TP21)(int);
void g21(void) { __attribute__((deprecated)) int (*lp)(int) = 0; (void)lp; }
struct S21 { __attribute__((deprecated)) int (*mp)(int); };
__attribute__((packed)) int (*o22)(const char *, ...);
typedef __attribute__((packed)) int TF22(const char *, ...);
typedef __attribute__((packed)) int (*TP22)(int);
void g22(void) { __attribute__((packed)) int (*lp)(int) = 0; (void)lp; }
struct S22 { __attribute__((packed)) int (*mp)(int); };
__attribute__((nonnull)) int (*on)(const char *);
typedef __attribute__((nonnull)) int TFN(const char *);
typedef __attribute__((nonnull)) int (*TPN)(char *);
void gn(void) { __attribute__((nonnull)) int (*ln)(char *) = 0; (void)ln; }
struct SN { __attribute__((nonnull)) int (*mn)(char *); };
__attribute__((alloc_size(1))) void *(*af)(int);
typedef __attribute__((alloc_size(1))) void *TA(int);
int __attribute__((cold)) *(*cs)(void);
__attribute__((cold)) int (*(*cx)(void))(int);
#define fpc(x) x
__attribute__((cold)) int (*fpc)(void);
int main(void) { return 0; }
