typedef struct FF FILE; typedef __builtin_va_list va_list;
int printf(const char *, ...); int fprintf(FILE *, const char *, ...); int snprintf(char *, unsigned long, const char *, ...); int sprintf(char *, const char *, ...);
int vprintf(const char *, va_list); int vfprintf(FILE *, const char *, va_list); int vsnprintf(char *, unsigned long, const char *, va_list); int fscanf(FILE *, const char *, ...); int vfscanf(FILE *, const char *, va_list);
int syslog_like(int, const char *, ...) __attribute__((format(printf, 2, 3)));
int asprintf(char **, const char *, ...);
int puts(const char *);
void f(FILE *g, char *b, va_list ap) {
  printf(0);
  fprintf(g, 0); fprintf(0, "a");
  snprintf(b, 1, 0); snprintf(0, 0, "a");
  sprintf(b, 0); sprintf(0, "a");
  vprintf(0, ap);
  vfprintf(g, 0, ap); vfprintf(0, "a", ap);
  vsnprintf(b, 1, 0, ap);
  fscanf(g, 0); fscanf(0, "%d", (int *)b);
  syslog_like(1, 0);
  __builtin_printf(0); __builtin_sprintf(0, 0); __builtin_strlen(0); __builtin_snprintf(b, 1, 0);
  puts(0);
}
int vfscanf(FILE *, const char *, va_list); 
void f2(FILE *g, char *b, va_list ap) {
  vfscanf(g, 0, ap); vfscanf(0, "a", ap);
  __builtin_vprintf(0, ap); __builtin_vsprintf(0, 0, ap); __builtin_vsnprintf(0, 1, 0, ap); __builtin_scanf(0); __builtin_sscanf(0, 0); __builtin_vscanf(0, ap); __builtin_vsscanf(0, 0, ap);
  __builtin_fprintf(0, 0);  __builtin_fscanf(0, 0);
  __builtin___sprintf_chk(0, 0, 1, 0);  __builtin___snprintf_chk(0, 1, 0, 1, 0); __builtin___printf_chk(0, 0); __builtin___fprintf_chk(0, 0, 0);
  __builtin___vsprintf_chk(0, 0, 1, 0, ap); __builtin___vsnprintf_chk(0, 1, 0, 1, 0, ap); __builtin___vprintf_chk(0, 0, ap);
  __builtin_memcpy(0, 0, 1); __builtin_strcpy(0, 0); 
}
