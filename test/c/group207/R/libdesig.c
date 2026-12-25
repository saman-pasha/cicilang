unsigned long strlen(const char *s) { unsigned long n = 0; while (*s++) n++; return n; }
int f(void) { int n = strlen; return n; }
void *memcpy(void *, const void *, unsigned long);
int g(void) { int n = memcpy; return n; }
