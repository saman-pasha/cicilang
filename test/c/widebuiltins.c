/* the wide string functions and the C23 math functions declared again with other types: clang's words of a library builtin
   declared again, on three targets (1.6.173), for the driver gate */
char *wcschr(const char *, int);
long wcscmp(const int *, const int *);
int wcsncmp(const int *, const int *, int);
int wcslen(const int *);
char *wmemchr(const char *, int, unsigned long);
int wmemcmp(const char *, const char *, unsigned long);
char *wmemcpy(char *, const char *, unsigned long);
char *wmemmove(char *, const char *, unsigned long);
double fmaximum_num(float, float);
float fminimum_numf(double, double);
int ok1(void);
int * wcschr2(const int *, int);
