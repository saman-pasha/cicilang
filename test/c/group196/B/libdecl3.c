/* ... each block's declaration, its note at the unit's first (1.6.196) */
int f(void) { int malloc(int); return 0; }
int g(void) { int malloc(int); return 0; }
int h(void) { void *malloc(unsigned long); return 0; }
int i(void) { int malloc(long); return 0; }
int j(void) { int free(int); { int free(int); } int free(int); return 0; }
int k(void) { char *strcpy(char *, const char *); return 0; }
int strcpy(int);
int free(int);
int free(int);
int l(void) { int free(int); return 0; }
int puts2(int);
int fprintf(int);
int m(void) { int fprintf(int); int fscanf(int); return 0; }
int n(void) { int fscanf(int); return 0; }
int fscanf(int);
int strlen(x) char *x; { return 0; }
int isalpha(x) char x; { return 0; }
double fmod(x) double x; { return 0; }
