/* a function puts a view of its parameter text in the caller view, a flow that each call answers for */
#include <stdio.h>
#include <string_view.pl>
static void put(string_view *to, const char *text) { string_view w = text; *to = w; }
int main(void) { string_view v = "abc"; char b[4] = "xy"; put(&v, b); printf("%c %d\n", v[0], (int)len(v)); return 0; }
