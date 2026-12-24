int abs(int); long labs(long); long long llabs(long long); int isalpha(int c); int toupper(int); void exit(int); void _Exit(int) __attribute__((noreturn));
long strtol(const char *, char **, int); unsigned long long strtoull(const char *, char **, int); double strtod(const char *s, char **e); char *strtok(char *, const char *);
int vprintf(const char *, __builtin_va_list); int vsnprintf(char *, unsigned long, const char *, __builtin_va_list); void *aligned_alloc(unsigned long, unsigned long);
char *strerror(int); double nan(const char *); int vfork(void); unsigned long strxfrm(char *, const char *, unsigned long); int strcasecmp(const char *, const char *);
int isdigit(double d);
int tolower();
int isspace(char c);
void labs2(int);
unsigned long strtoul(const char *, char *, int);
int vscanf(const char *);
int vsprintf(char *, const char *, void *);
int main(void) { return 0; }
