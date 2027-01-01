/* builtins' names that the unit declares itself -- static, inline, extern inline, external, a block's -- each called and thrown
   away: no library function's attribute (1.6.173), for the driver gate */
static int isspace(int c) { return c; }
static inline int isprint(int c) { return c; }
inline int isalpha(int c) { return c; }
extern inline int isupper(int c) { return c; }
int islower(int c) { return c; }
static int abs(int c);
static double sqrt(double c) { return c; }
void f(int i) {
  isspace(i);
  isprint(i);
  isalpha(i);
  isupper(i);
  islower(i);
  abs(i);
  sqrt(1.5);
  { int toupper(int); toupper(i); }
  { extern int tolower(int); tolower(i); }
}
static int abs(int c) { return c; }
