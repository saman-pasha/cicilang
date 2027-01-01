// (1.6.218) the header of statinl1.c
static int hid(void) { return 1; }
static inline int hin(void) { return 1; }
static int hcon(int) __attribute__((const));
static int hpu(int) __attribute__((pure));
static int hcon(int a) { return a; }
static int hpu(int a) { return a; }
static int sv;
extern int ev;
enum { EN = 3 };
inline int f1(void) { return hid() + hin() + hcon(1) + hpu(2) + sv + ev + EN; }
extern inline int f2(void) { return hid(); }
static inline int f3(void) { return hid(); }
int f4(void) { return hid(); }
inline int f5(void);
int f5(void) {
  static int loc = 1;
  int hid = 2;
  return hid + loc
    + sizeof(sv) + sizeof sv;
}
int f6(void);
inline int f6(void) { int (*p)(void) = hid; p = &hid; return p() + (hid)(); }
static int f7(void);
inline int f7(void) { return hid(); }
extern int f8(void);
inline int f8(void) { extern int ev; return ({ sv; }); }
inline __attribute__((gnu_inline)) int f9(void) { return sv; }
inline __attribute__((always_inline)) int f10(void) { return sv; }
int f11(void) { return sv; }
int inline
f12(void) { return sv; }
