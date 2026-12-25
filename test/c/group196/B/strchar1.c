/* a character literal added to a character pointer (1.6.214) */
void sp(int i, char ch) { const char *s = "ab" + i; const char *t = "ab" + 'c'; const char *u = 'c' + "ab"; const char *v = "ab" + ch; char b[4]; char *w = b + 'c'; const char *x = "abc" + 2; const char *y = "abc" + 3; const char *z = "abc" + 4; (void)s; (void)t; (void)u; (void)v; (void)w; (void)x; (void)y; (void)z; }
const char *gs = "ab" + 1; const char *gt = "abc" + 0;
