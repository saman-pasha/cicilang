/* a function puts a view of its parameter text in the caller view, a flow that each call answers for */
#include <stdio.h>
#include <string_view.pl>
static void put(string_view *to, const char *text) { string_view w = text; *to = w; }
static void bad(string_view *to) { char b[4] = "xy"; put(to, b); }
int main(void) { string_view v = "abc"; bad(&v); printf("%d\n", (int)v[0]); return 0; }
