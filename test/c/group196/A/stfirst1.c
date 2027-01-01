// (1.6.218) a function that an earlier declaration makes static, defined with no static
static int f7(void);
inline int f7(void) { return 3; }
static int f8(int);
int f8(int a) { return a + f7(); }
static int f9(int);
extern inline int f9(int a) { return a + f7(); }
inline int f10(void) { return 5; }
extern int f10(void);
static inline int f11(void);
int f11(void) { return 1; }
static int f12(void);
inline int f12(void);
int f12(void) { return 1; }
int main(void) { return f7() + f8(1) + f9(1) + f10() + f11() + f12() - 20; }
