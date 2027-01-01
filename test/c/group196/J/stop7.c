/* a type's name before a value, a string, an operator and a brace, one whose typedef has an attribute after the name, the file's and a block's */
typedef long ai __attribute__((aligned(16)));
typedef int I;
int f0(int p) { ai 3; return p; }
int f1(int p) { ai !p; return p; }
int f2(int p) { ai {p;} return p; }
int f3(int p) { p++; I "a"; return p; }
int f4(int p) { typedef long bi __attribute__((aligned(16))); bi 3; return p; }
int f5(int p) { typedef int ci __attribute__((unused)), J; J ~p; return p; }
