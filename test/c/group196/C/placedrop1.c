// 1.6.214: an instance's object stored through a parameter: its old value is dropped first
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
static void put(track<int> *slot, const char *tag) { *slot = tracked<int>(tag, 9); }
static void twice(track<int> *slot) { *slot = tracked<int>("c", 1); *slot = tracked<int>("d", 2); }
int main(void) { track<int> a = tracked<int>("a", 1); put(&a, "b"); printf("%d\n", a.val); twice(&a); printf("%d\n", a.val); return 0; }
