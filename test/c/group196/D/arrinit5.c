// a wide literal, a record's array, a const one (1.6.196)
#include <wchar.h>
wchar_t w1[] = L"ab";
struct T { int x; }; struct T d6[2] = d6;
int d7[] = (int[]){ 1, 2 };
const int d9[2] = w1;
float e4[1] = 1.0f;
int main(void) { return sizeof(d7); }
