#define F(x) "\x100" x
const char *a = F("a");
#undef F
#define F(x, ...) x
const char *b = F("b", 1);
