enum color { RED, GREEN };
static int cv(enum color c) { return c == GREEN ? RED : GREEN; }
static int fv(void) { return __LINE__ + (int)sizeof(enum color); }
