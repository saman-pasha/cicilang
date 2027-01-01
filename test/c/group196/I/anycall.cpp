// a call by name whose name is an instance's type too is its operand's own function, and a value of the type where the operand has none (1.6.214)
#include <any.pl>
#include <bitset.pl>
#include <string.pl>
#include <stdio.h>
int main() { any<> a = 5; bitset<8> bits = "10101010"; string s = string("abc"); any<> b = any(7); printf("%d %d %d %d\n", any_cast<int>(a), (int)any(bits), (int)len(s), any_cast<int>(b)); return 0; }
