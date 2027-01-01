#ifdef SIZE_MAX
enum { big = 1 };
#else
enum { big = 0 };
#endif
static int impl(void);
#ifdef P_IMPL
static int impl(void) { return 12; }
#endif
