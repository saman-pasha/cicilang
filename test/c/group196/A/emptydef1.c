/* a definition of an empty list has no parameters, and its prototype before it does (1.6.218; C17 6.7.6.3/15) */
#include <stdlib.h>
int f(int);
int f() { return 1; }
int abs() { return 1; }
int h();
int h(int);
int h() { return 1; }
typedef int fn(int);
fn p;
int p() { return 1; }
int ok(void);
int ok() { return 1; }
int use(void) { return ok(1); }
