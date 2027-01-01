/* C23's bool and _Bool are one type (1.6.218) */
int printf(const char *, ...);
int main(void) { bool b = true; printf("%d%d%d\n", _Generic(b, _Bool: 1, default: 0), _Generic((_Bool)1, bool: 1, default: 0), _Generic(true, _Bool: 1, default: 0)); return 0; }
