/* a call declares its function, `int g()', for its own later declaration (1.6.203; C90 6.3.2.2) */
#include "im1.h"
void f(void) { g(1); h(); g(2); }
double g(int a) { return a; }
static int h(void) { return 1; }
void k(void) { p(1); q(2); r(1.0f); s('a'); w(); }
int p(int a) { return a; }
void q(int a);
int r(float x) { return x; }
int s(char c);
void q(int a) { }
extern int *w(void);
static void helper(void) { }
static double dup2x(int x) { return x; }
int main(void) { return 0; }
