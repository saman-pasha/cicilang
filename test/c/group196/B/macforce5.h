#define VAL6 (299 + 1)
static signed char v6a = VAL6;
#undef VAL6
#define VAL6 (400 + 1)
static signed char v6b = VAL6;
static int f6(void) { return v6a + v6b; }
