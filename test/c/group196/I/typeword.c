#include <stdio.h>
#include <stdlib.h>
#include <string.pl>
#include <bitset.pl>
#include <variant.pl>
typedef unsigned long long u64; typedef const char *text; typedef char ch; typedef unsigned long ul;
int main(void) { string s = "ab"; text t = "ab"; ch c = 'c'; s += c; printf("%d %s\n", s == t, c_str(s)); s += t; bitset<8> b = 5; u64 x = 5; printf("%d %s\n", b == x, c_str(s)); variant<int, unsigned long> v = (ul)3; printf("%zu\n", index(v)); size_t z = 4; v = z; printf("%zu\n", index(v)); return 0; }
