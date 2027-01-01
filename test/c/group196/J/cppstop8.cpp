// a type's name before a string and an operator
typedef long ai __attribute__((aligned(16)));
int f0(int p) { ai !p; return p; }
int f1(int p) { typedef int bi __attribute__((unused)); bi "a"; return p; }
