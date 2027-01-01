/* a key that is a text: the program says whether its address or its characters are the key */
#include <stdio.h>
#include <unordered_set.pl>
int main(void) { unordered_set<const char *> s; insert(s, "a"); printf("%zu\n", len(s)); return 0; }
