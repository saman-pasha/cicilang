/* an enumerator with no value after its `=': the names stand, and the rest of the enumeration is read */
enum E { A =, B, C = };
int x[B + 1];
int f(void) { return A + C; }
int g = nope;
