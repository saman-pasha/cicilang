enum U { U0 = 0, U1 = 0x80000000 };
int puts(const char *);
int main(void) { if (U1 > -1) puts("gt"); else puts("le"); return 0; }
